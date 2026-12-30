spx_call_shape <- function(strike, value, forward) {
  x <- strike / forward
  slopes <- diff(value) / diff(x)
  change <- diff(slopes)
  worst <- which.min(change)
  tolerance <- 1e-9
  data.frame(
    bound_failures = sum(value < pmax(1 - x, 0) - tolerance | value > 1 + tolerance),
    increasing_spreads = sum(slopes > tolerance),
    steep_spreads = sum(slopes < -1 - tolerance),
    decreasing_slopes = sum(change < -tolerance),
    left_strike = strike[worst], middle_strike = strike[worst + 1L],
    right_strike = strike[worst + 2L], left_slope = slopes[worst],
    right_slope = slopes[worst + 1L])
}

spx_stress_slice <- function(fit, skew) {
  term <- fit$series[2L, ]
  selected <- fit$groups[[2L]]
  domain <- term$forward * fit$domain
  inside <- function(strike) strike[strike > domain[1L] & strike < domain[2L]]
  anchors <- c(domain[1L], inside(fit$pairs$strike[selected]), domain[2L])
  mesh <- function(step) sort(unique(c(anchors,
    inside(seq(ceiling(domain[1L] / step) * step, floor(domain[2L] / step) * step,
      by = step)))))

  raw_mark <- function(strike) {
    x <- strike / term$forward
    price <- approx(fit$nodes[[2L]], fit$value[selected], xout = x)$y
    base_vol <- mapply(spx_volatility, price, x, term$time)
    shock <- 0.04 + skew * 0.05 * pmax(1 - x, 0) / 0.08
    mapply(spx_normalized_call, x, term$time, base_vol + shock)
  }

  steps <- c(5, 1)
  meshes <- lapply(steps, mesh)
  raw <- lapply(meshes, raw_mark)
  before <- do.call(rbind, Map(function(strike, prices) {
    spx_call_shape(strike, prices, term$forward)
  }, meshes, raw))
  fail_columns <- seq_len(4L)
  repair <- any(before[, fail_columns] != 0)
  anchor_marks <- raw_mark(anchors)
  if (repair) {
    # Preserve the stressed marks at the original strikes. Linear prices
    # between those anchors can enforce shape only if the anchors pass.
    stopifnot(all(spx_call_shape(anchors, anchor_marks, term$forward)[, fail_columns] == 0))
  }
  corrected <- if (repair) {
    lapply(meshes, function(strike) approx(anchors, anchor_marks, xout = strike)$y)
  } else {
    raw
  }
  after <- do.call(rbind, Map(function(strike, prices) {
    spx_call_shape(strike, prices, term$forward)
  }, meshes, corrected))
  stopifnot(all(after[, fail_columns] == 0))
  adjustment <- Map(function(a, b) max(abs(a - b)), raw, corrected)
  list(
    marks = data.frame(strike = anchors, call = anchor_marks),
    checks = data.frame(step = steps, nodes = lengths(meshes), before,
      remaining_failures = rowSums(after[, fail_columns]),
      max_change_points = unlist(adjustment) * term$discount * term$forward),
    domain = domain)
}

spx_hedge_comparison <- function(fit) {
  positions <- data.frame(
    option = c("Call", "Put", "Put", "Call", "Put", "Put"),
    strike = c(4450, 4450, 4250, 4650, 4125, 4175),
    unhedged = c(-1, -1, 0, 0, 0, 0),
    two_sided = c(-1, -1, 1, 1, 0, 0),
    downside = c(-1, -1, 0, 0, 1, 1))
  quotes <- subset(fit$pairs, expiry == 2L)
  quotes <- quotes[match(positions$strike, quotes$strike), ]
  term <- fit$series[2L, ]
  multiplier <- 100
  budget <- 6000
  x <- positions$strike / term$forward
  stopifnot(all(x >= fit$domain[1L] & x <= fit$domain[2L]))
  long <- positions$unhedged == 0
  call <- positions$option == "Call"
  bid <- ifelse(call, quotes$bid_1545_call, quotes$bid_1545_put)
  ask <- ifelse(call, quotes$ask_1545_call, quotes$ask_1545_put)
  bid_size <- ifelse(call, quotes$bid_size_1545_call, quotes$bid_size_1545_put)
  ask_size <- ifelse(call, quotes$ask_size_1545_call, quotes$ask_size_1545_put)
  stopifnot(all(bid_size[!long] >= 1), all(ask_size[long] >= 1))
  entry <- ifelse(long, ask, bid)
  baseline <- ifelse(call, quotes$call, quotes$put)
  annual_vol <- quotes$volatility
  d1 <- -log(x) / (annual_vol * sqrt(term$time)) + annual_vol * sqrt(term$time) / 2
  scale <- term$discount * term$forward
  unit_vega <- scale * dnorm(d1) * sqrt(term$time) * 0.01
  parallel <- spx_stress_slice(fit, skew = FALSE)
  skew <- spx_stress_slice(fit, skew = TRUE)
  revalue <- function(scenario) {
    index <- match(positions$strike, scenario$marks$strike)
    stopifnot(!anyNA(index))
    # A put at the same strike uses the same stressed implied volatility.
    call_value <- scale * scenario$marks$call[index]
    call_value - ifelse(call, 0, scale * (1 - x))
  }
  parallel_marks <- revalue(parallel)
  skew_marks <- revalue(skew)
  inventory <- as.matrix(positions[, c("unhedged", "two_sided", "downside")])
  portfolio <- function(leg) as.vector(multiplier * crossprod(inventory, leg))
  spend <- portfolio(ifelse(long, ask, 0))
  stopifnot(all(spend <= budget), sum(abs(inventory[!long, 1L])) == 2)
  comparison <- data.frame(
    book = c("Unhedged", "Two-sided", "Downside"),
    purchase = spend, vega = portfolio(unit_vega),
    entry_slippage = portfolio(baseline - entry),
    parallel = portfolio(parallel_marks - entry),
    skew = portfolio(skew_marks - entry))
  two_sided <- positions$two_sided != 0
  ledger <- data.frame(option = positions$option[two_sided],
    strike = positions$strike[two_sided], contracts = positions$two_sided[two_sided],
    price_side = ifelse(long[two_sided], "Ask", "Bid"), entry = entry[two_sided],
    parallel = parallel_marks[two_sided], skew = skew_marks[two_sided])
  stopifnot(abs(multiplier * sum(ledger$contracts * (ledger$skew - ledger$entry)) -
                 comparison$skew[2L]) < 1e-8)
  list(comparison = comparison, budget = budget, loss_limit = 4500,
       deep_shock = max(0.04 + 0.05 * pmax(1 - x, 0) / 0.08),
       baseline_forward = term$forward, domain = parallel$domain,
       shape = rbind(data.frame(shock = "Parallel", parallel$checks),
                     data.frame(shock = "Skew", skew$checks)),
       ledger = ledger)
}
