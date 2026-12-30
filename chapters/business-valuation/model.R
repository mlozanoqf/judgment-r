valuation_inputs <- function(directory) {
  read <- function(file) read.csv(file.path(directory, file), stringsAsFactors = FALSE)
  history <- read("orly_history.csv")
  notes <- read("notes.csv")
  market <- read("market.csv")
  scenarios <- read("scenarios.csv")
  peers <- read("peers.csv")
  precedents <- read("precedents.csv")
  stopifnot(identical(history$year, 2023:2025),
    identical(scenarios$scenario, c("Downside", "Central", "Upside")))
  day <- as.Date("2026-03-04")
  stopifnot(all(as.Date(market$public_date) <= day),
    all(as.Date(peers$public_date) <= day), all(as.Date(peers$price_date) == day),
    all(as.Date(precedents$public_date) <= day))
  notes_value <- setNames(notes$value, notes$variable)
  market_value <- setNames(market$value, market$variable)
  stopifnot(!anyDuplicated(names(notes_value)), !anyDuplicated(names(market_value)))
  year0 <- history[nrow(history), ]
  carrying_debt <- year0$debt_current + year0$debt_noncurrent
  fair_debt <- carrying_debt - notes_value[["senior_debt_book"]] +
    notes_value[["senior_debt_fair"]] + sum(notes_value[["finance_lease_disclosed"]], na.rm = TRUE)
  stopifnot((notes_value[["shares_latest"]] / 1e6) > 0, fair_debt > 0,
    year0$trade_ap > notes_value[["supplier_finance"]],
    max(abs(with(history, revenue - cogs - sga - ebit))) < .002,
    max(abs(with(history, pretax - tax - net_income))) < .002)
  list(day = day, history = history, last = year0, notes = notes,
    note = notes_value, market = market, quote = market_value, scenarios = scenarios,
    peers = peers, precedents = precedents, fair_debt = fair_debt,
    cash = year0$cash, shares_m = (notes_value[["shares_latest"]] / 1e6),
    price = market_value[["orly_close"]], treasury = market_value[["treasury_10y"]])
}

valuation_cost_of_capital <- function(case, scenario, semiannual = FALSE) {
  market_equity <- case$price * case$shares_m
  debt_to_equity <- case$fair_debt / market_equity
  weight_debt <- debt_to_equity / (1 + debt_to_equity)
  equity_beta <- scenario$beta_asset * (1 + (1 - scenario$tax) * debt_to_equity)
  risk_free <- case$treasury
  cost_debt <- case$treasury + scenario$debt_spread
  if (semiannual) {
    risk_free <- (1 + risk_free / 2)^2 - 1
    cost_debt <- (1 + cost_debt / 2)^2 - 1
  }
  cost_equity <- risk_free + equity_beta * scenario$erp
  wacc <- (1 - weight_debt) * cost_equity + weight_debt * cost_debt * (1 - scenario$tax)
  c(market_equity = market_equity, debt_to_equity = debt_to_equity, weight_debt = weight_debt,
    equity_beta = equity_beta, cost_equity = cost_equity, cost_debt = cost_debt, wacc = wacc)
}

valuation_forecast <- function(case, scenario) {
  y <- seq_len(10)
  last <- case$last
  growth1 <- scenario$revenue_2026 / last$revenue - 1
  growth <- approx(c(1, 5, 10), c(growth1, scenario$growth_y5, scenario$g), xout = y)$y
  revenue <- last$revenue * cumprod(1 + growth)
  margin <- seq(scenario$margin_y1, scenario$margin_mature, length.out = length(y))
  ebit <- revenue * margin
  nopat <- ebit * (1 - scenario$tax)
  da <- revenue * scenario$da_share
  owc0 <- with(last, receivables + inventory - trade_ap)
  owc_share <- seq(owc0 / last$revenue, scenario$owc_mature, length.out = 11)[-1]
  owc <- revenue * owc_share
  delta_owc <- diff(c(owc0, owc))
  # In year 10 the capex plan reaches the mature reinvestment rate.
  mature_capex <- da[10] + nopat[10] * scenario$g / scenario$terminal_roic - delta_owc[10]
  capex <- revenue * approx(c(1, 5, 10),
    c(scenario$capex_2026 / scenario$revenue_2026, scenario$capex_y5_share,
      mature_capex / revenue[10]), xout = y)$y
  fcff <- nopat + da - capex - delta_owc
  close_2026 <- as.Date("2026-12-31")
  stub <- as.numeric(close_2026 - case$day) / 365
  data.frame(year = 2025 + y, time = stub + y - 1, growth, revenue, margin, ebit,
    nopat, da, capex, owc, delta_owc, fcff, dated_fcff = fcff * c(stub, rep(1, 9)))
}

valuation_dcf <- function(case, scenario, discount = NULL, terminal_growth = NULL,
                          debt_like_supplier = FALSE) {
  cost <- valuation_cost_of_capital(case, scenario)
  if (is.null(discount)) discount <- cost[["wacc"]]
  if (is.null(terminal_growth)) terminal_growth <- scenario$g
  stopifnot(is.finite(discount), discount > terminal_growth,
    terminal_growth >= 0, scenario$terminal_roic > terminal_growth)
  path <- valuation_forecast(case, scenario)
  last <- path[nrow(path), ]
  terminal_nopat <- last$nopat * (1 + terminal_growth)
  terminal_reinvestment <- terminal_nopat * terminal_growth / scenario$terminal_roic
  debt <- case$fair_debt
  if (debt_like_supplier) {
    supplier <- case$note[["supplier_finance"]]
    balance <- supplier * path$revenue / case$last$revenue
    # Keep the fixed investment plan. Remove only the increase in supplier
    # funding from each full-year flow, then date the first flow once.
    path$owc <- path$owc + balance
    path$delta_owc <- path$delta_owc + diff(c(supplier, balance))
    path$fcff <- with(path, nopat + da - capex - delta_owc)
    path$dated_fcff <- path$fcff
    path$dated_fcff[1L] <- path$fcff[1L] * path$time[1L]
    terminal_reinvestment <- terminal_reinvestment + tail(balance, 1L) * terminal_growth
    debt <- debt + supplier
  }
  terminal_fcff <- terminal_nopat - terminal_reinvestment

  pv_explicit <- sum(path$dated_fcff / (1 + discount)^path$time)
  terminal_value <- terminal_fcff / (discount - terminal_growth)
  pv_terminal <- terminal_value / (1 + discount)^last$time
  ev <- pv_explicit + pv_terminal
  equity <- ev + case$cash - debt
  list(path = path, cost = cost, wacc = discount, g = terminal_growth,
    terminal_nopat = terminal_nopat, terminal_reinvestment = terminal_reinvestment,
    terminal_fcff = terminal_fcff, terminal_value = terminal_value,
    net_debt = debt - case$cash, pv_explicit = pv_explicit, pv_terminal = pv_terminal,
    ev = ev, equity = equity, price = equity / case$shares_m)
}

valuation_reverse <- function(case, central) {
  gaps <- c(-.015, 0, .020, .040)
  pieces <- lapply(gaps, function(extra_growth) {
    scenario <- central
    scenario$growth_y5 <- central$growth_y5 + extra_growth
    difference <- function(margin) {
      scenario$margin_mature <- margin
      valuation_dcf(case, scenario)$price - case$price
    }
    interval <- c(.08, .38)
    feasible <- prod(vapply(interval, difference, numeric(1))) <= 0
    margin <- if (feasible) uniroot(difference, interval, tol = 1e-10)$root else NA_real_
    data.frame(growth_y5 = scenario$growth_y5, mature_margin = margin,
      implied_price = if (feasible) difference(margin) + case$price else NA_real_)
  })
  do.call(rbind, pieces)
}

valuation_public_peers <- function(case) {
  p <- case$peers
  p$equity <- p$price * p$shares_m
  p$net_debt <- p$debt + p$finance_lease - p$cash
  p$ev <- p$equity + p$net_debt
  p$ebitda <- p$ebit + p$da
  p$ev_sales <- p$ev / p$sales
  p$ev_ebit <- ifelse(p$ebit > 0, p$ev / p$ebit, NA_real_)
  p$ev_ebitda <- ifelse(p$ebitda > 0, p$ev / p$ebitda, NA_real_)
  p
}

valuation_scenario_inputs <- function(scenarios) {
  rows <- do.call(rbind, unname(scenarios))
  inputs <- rows[c("scenario", "revenue_2026", "growth_y5", "margin_mature",
                   "owc_mature", "terminal_roic")]
  inputs[3:6] <- 100 * inputs[3:6]
  inputs
}

valuation_scenario_table <- function(values) {
  do.call(rbind, lapply(names(values), function(name) {
    m <- values[[name]]
    data.frame(Scenario = name, WACC_pct = 100 * m$wacc, Terminal_growth_pct = 100 * m$g,
      EV = m$ev, Equity = m$equity, Per_share = m$price, Terminal_share_pct = 100 * m$pv_terminal / m$ev)
  }))
}

valuation_rate_check <- function(case, scenario) {
  direct <- valuation_dcf(case, scenario)
  alternative <- valuation_cost_of_capital(case, scenario, semiannual = TRUE)
  changed <- valuation_dcf(case, scenario, discount = alternative[["wacc"]])
  data.frame(scenario = scenario$scenario, proxy_wacc = direct$wacc, proxy_price = direct$price,
    effective_wacc = changed$wacc, effective_price = changed$price)
}

valuation_grid <- function(case, scenario) {
  wacc <- valuation_cost_of_capital(case, scenario)[["wacc"]]
  grid <- expand.grid(WACC = wacc + c(-.01, -.005, 0, .005, .01),
    Growth = scenario$g + c(-.01, -.005, 0, .005, .01))
  grid$Price <- mapply(function(w, g) valuation_dcf(case, scenario, w, g)$price,
    grid$WACC, grid$Growth)
  grid
}

valuation_lenses <- function(scenarios, peers, buyer) {
  stopifnot(isTRUE(all.equal(buyer$standalone_equity,
    scenarios$Equity[scenarios$Scenario == "Central"])))
  data.frame(Approach = c(paste("DCF", tolower(scenarios$Scenario)),
      peers$Basis, "Conditional buyer offer", "Buyer ceiling", "Market close"),
    Per_share = c(scenarios$Per_share, peers$Per_share, buyer$bids$offer[buyer$bids$scenario == "Base"],
      buyer$base$ceiling_per_share, buyer$market_price))
}
