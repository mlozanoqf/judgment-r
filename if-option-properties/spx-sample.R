# Calculations for the Cboe DataShop demonstration archive. Supply the
# archive obtained from the original provider; it is not part of this package.
spx_check_archive <- function(archive) {
  hash <- "981be1aafe6970e798d5be42f049e6c5b6e507f01cb1509ab513e9bc2e08da24"
  if (!identical(digest::digest(file = archive, algo = "sha256"), hash))
    stop("The DataShop demonstration archive does not match the recorded file.")
  invisible(archive)
}

spx_read_sample <- function(archive) {
  spx_check_archive(archive)
  file <- "UnderlyingOptionsEODCalcs_2023-08-25_cgi_or_historical.csv"
  chain <- read.csv(unz(archive, file), stringsAsFactors = FALSE)
  valuation <- as.Date("2023-08-25")
  expiry <- as.Date(c("2023-09-15", "2023-10-20", "2023-11-17"))
  # All three SPXW expirations are Fridays with full trading sessions.
  payment <- as.Date(c("2023-09-18", "2023-10-23", "2023-11-20"))
  strikes <- seq(4100, 4750, 25)
  sample <- subset(chain, underlying_symbol == "^SPX" & root == "SPXW" &
                     quote_date == valuation & expiration %in% as.character(expiry) &
                     strike %in% strikes)
  sample <- sample[, c("expiration", "strike", "option_type", "bid_1545",
                       "ask_1545", "bid_size_1545", "ask_size_1545")]
  stopifnot(nrow(sample) == 2L * length(strikes) * length(expiry),
            !anyDuplicated(sample[, c("expiration", "strike", "option_type")]),
            all(sample$bid_size_1545 > 0), all(sample$ask_size_1545 > 0),
            all(sample$bid_1545 > 0 & sample$ask_1545 >= sample$bid_1545))
  calls <- subset(sample, option_type == "C", select = -option_type)
  puts <- subset(sample, option_type == "P", select = -option_type)
  pairs <- merge(calls, puts, by = c("expiration", "strike"), suffixes = c("_call", "_put"))
  pairs$expiry <- match(pairs$expiration, as.character(expiry))
  observed <- as.POSIXct(paste(valuation, "15:45:00"), tz = "America/New_York")
  fixing <- as.POSIXct(paste(expiry, "16:00:00"), tz = "America/New_York")
  series <- data.frame(expiration = expiry,
                       time = as.numeric(difftime(fixing, observed, units = "days")) / 365,
                       discount = (1 + 0.0530 / 360)^(-as.numeric(payment - valuation)))
  list(pairs = pairs, series = series)
}

spx_normalized_call <- function(x, time, volatility) {
  total_sd <- volatility * sqrt(time)
  if (total_sd == 0) return(pmax(1 - x, 0))
  d1 <- -log(x) / total_sd + total_sd / 2
  pnorm(d1) - x * pnorm(d1 - total_sd)
}

spx_volatility <- function(call, x, time) {
  uniroot(function(vol) spx_normalized_call(x, time, vol) - call,
          interval = c(0, 3), tol = 1e-12)$root
}

# Interpolation weights in forward moneyness, within a quoted range only.
spx_row <- function(x, nodes, indices, total) {
  stopifnot(x >= nodes[1L], x <= tail(nodes, 1L))
  left <- findInterval(x, nodes, rightmost.closed = TRUE)
  w <- (x - nodes[left]) / (nodes[left + 1L] - nodes[left])
  row <- numeric(total)
  row[indices[c(left, left + 1L)]] <- c(1 - w, w)
  row
}

spx_fit_sample <- function(archive) {
  data <- spx_read_sample(archive)
  pairs <- data$pairs
  series <- data$series
  discount <- series$discount[pairs$expiry]
  # A sale uses the bid and a purchase uses the ask. The intersection
  # of these intervals tests whether all strikes share a feasible forward.
  pairs$forward_bid <- pairs$strike + (pairs$bid_1545_call - pairs$ask_1545_put) / discount
  pairs$forward_ask <- pairs$strike + (pairs$ask_1545_call - pairs$bid_1545_put) / discount
  series$forward_bid <- as.vector(tapply(pairs$forward_bid, pairs$expiry, max))
  series$forward_ask <- as.vector(tapply(pairs$forward_ask, pairs$expiry, min))
  stopifnot(all(series$forward_bid <= series$forward_ask))
  series$forward <- (series$forward_bid + series$forward_ask) / 2
  forward <- series$forward[pairs$expiry]
  scale <- discount * forward
  x <- pairs$strike / forward
  difference <- 1 - x
  low <- pmax(pairs$bid_1545_call / scale, pairs$bid_1545_put / scale + difference)
  high <- pmin(pairs$ask_1545_call / scale, pairs$ask_1545_put / scale + difference)
  stopifnot(all(low <= high))

  # Fit call prices, not volatilities, with strike and calendar conditions.
  n <- nrow(pairs)
  unit <- diag(n)
  constraints <- rbind(unit, -unit)
  bounds <- c(pmax(low, difference, 0), -pmin(high, 1))
  add_constraint <- function(row, bound) {
    constraints <<- rbind(constraints, row)
    bounds <<- c(bounds, bound)
  }
  groups <- split(seq_len(n), pairs$expiry)
  nodes <- lapply(groups, function(idx) x[idx])
  for (idx in groups) {
    step <- diff(x[idx])
    slopes <- (unit[idx[-1L], , drop = FALSE] -
                 unit[head(idx, -1L), , drop = FALSE]) / step
    add_constraint(rbind(slopes, -slopes, diff(slopes)),
                   c(rep(-1, nrow(slopes)), rep(0, 2L * nrow(slopes) - 1L)))
  }
  domain <- c(max(vapply(nodes, min, numeric(1))), min(vapply(nodes, max, numeric(1))))
  grid <- sort(unique(c(domain, x[x > domain[1L] & x < domain[2L]])))
  for (later in 2:nrow(series)) {
    earlier <- later - 1L
    for (u in grid) {
      left <- spx_row(u, nodes[[earlier]], groups[[earlier]], n)
      right <- spx_row(u, nodes[[later]], groups[[later]], n)
      add_constraint(right - left, 0)
    }
  }
  value <- quadprog::solve.QP(unit, (low + high) / 2, t(constraints), bounds)$solution
  tol <- 1e-9
  stopifnot(min(drop(constraints %*% value) - bounds) >= -tol,
            all(value > pmax(difference, 0)), all(value < 1))
  pairs$call <- value * scale
  pairs$put <- (value - difference) * scale
  pairs$volatility <- mapply(spx_volatility, value, x, series$time[pairs$expiry])
  stopifnot(all(pairs$call >= pairs$bid_1545_call - tol * scale),
            all(pairs$call <= pairs$ask_1545_call + tol * scale),
            all(pairs$put >= pairs$bid_1545_put - tol * scale),
            all(pairs$put <= pairs$ask_1545_put + tol * scale))
  list(pairs = pairs, series = series, domain = domain, grid = grid,
       nodes = nodes, groups = groups, value = value)
}

spx_surface <- function(fit, x, time) {
  stopifnot(x >= fit$domain[1L], x <= fit$domain[2L],
            time >= min(fit$series$time), time <= max(fit$series$time))
  slices <- vapply(fit$groups, function(idx) {
    row <- spx_row(x, fit$pairs$strike[idx] / fit$series$forward[fit$pairs$expiry[idx]],
                   idx, length(fit$value))
    sum(row * fit$value)
  }, numeric(1))
  price <- approx(fit$series$time, slices, xout = time)$y
  spx_volatility(price, x, time)
}

# Small derived tables for print. The original quote file is not exported.
spx_review_summary <- function(fit) {
  series <- fit$series
  example <- subset(fit$pairs, expiry == 2L & strike == 4450)
  scale <- series$discount[2L] * series$forward[2L]
  bounds <- c(example$bid_1545_call, example$ask_1545_call)
  smile <- expand.grid(moneyness = seq(0.94, 1.06, by = 0.02), expiry = 1:3)
  smile$volatility <- mapply(function(x, i) spx_surface(fit, x, series$time[i]),
                            smile$moneyness, smile$expiry)
  smile$expiration <- series$expiration[smile$expiry]
  list(parity = series[, c("expiration", "discount", "forward_bid", "forward_ask", "forward")],
       example = data.frame(strike = example$strike, bid = bounds[1L], ask = bounds[2L],
         vol_bid = spx_volatility(bounds[1L] / scale, example$strike / series$forward[2L], series$time[2L]),
         vol_ask = spx_volatility(bounds[2L] / scale, example$strike / series$forward[2L], series$time[2L]),
         fitted = example$call), smile = smile, domain = fit$domain,
       pairs = nrow(fit$pairs), calendar_points = length(fit$grid))
}

spx_replay_summary <- function(module, name, calculate) {
  saved <- readRDS(file.path(module, "data", paste0(name, ".rds")))
  archive <- Sys.getenv("JUDGMENT_OPTION_SAMPLE")
  if (!nzchar(archive)) return(saved)
  recalculated <- calculate(spx_fit_sample(archive))
  stopifnot(isTRUE(all.equal(recalculated, saved, tolerance = 1e-10)))
  recalculated
}

spx_plot_smiles <- function(smile) {
  dates <- unique(smile$expiration)
  colors <- c("#165A96", "#C55616", "#526345")
  plot(100 * smile$moneyness, 100 * smile$volatility, type = "n",
       xlab = "Strike as % of forward", ylab = "Annualized implied volatility (%)")
  for (i in seq_along(dates)) {
    section <- smile[smile$expiry == i, ]
    lines(100 * section$moneyness, 100 * section$volatility,
          col = colors[i], lty = i, lwd = 2)
    points(100 * section$moneyness, 100 * section$volatility,
           col = colors[i], pch = c(16, 17, 15)[i], cex = 0.8)
  }
  legend("topright", format(dates, "%b %d, %Y"), col = colors, lty = 1:3,
         pch = c(16, 17, 15), cex = 0.85, lwd = 2, bty = "n")
}
