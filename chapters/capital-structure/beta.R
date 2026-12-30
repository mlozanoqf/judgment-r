## ---- capital-beta-data-source ----
capital_beta_sources <- function() {
  cut <- as.Date("2026-03-31")
  first <- as.Date("2021-03-01")
  assets <- c("WMT", "MSFT", "HD", "SPY")
  epoch <- function(date) sprintf("%.0f", as.numeric(as.POSIXct(date, tz = "UTC")))
  ticker_urls <- paste0(
    "https://query1.finance.yahoo.com/v8/finance/chart/", assets,
    "?interval=1d&period1=", epoch(first), "&period2=", epoch(cut + 1L),
    "&events=div%2Csplits%2CcapitalGains"
  )
  data.frame(
    name = c(assets, "Treasury"),
    file = c(paste0(assets, ".json"), "treasury.csv"),
    url = c(ticker_urls, paste0(
      "https://fred.stlouisfed.org/graph/fredgraph.csv?id=DGS1MO,DGS10",
      "&cosd=", first, "&coed=", cut
    )),
    stringsAsFactors = FALSE
  )
}

capital_beta_raw_dir <- function() {
  Sys.getenv("CAPITAL_BETA_RAW_DIR", unset = file.path(
    tools::R_user_dir("judgment-capital-structure", which = "cache"), "march-2026"
  ))
}

download_capital_beta <- function(raw_dir = capital_beta_raw_dir(), refresh = FALSE) {
  dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)
  sources <- capital_beta_sources()
  destination <- file.path(raw_dir, sources$file)
  handle <- curl::new_handle(useragent = "Mozilla/5.0", followlocation = TRUE,
                             failonerror = TRUE, connecttimeout = 15, timeout = 60)
  ca_bundle <- Sys.getenv("CURL_CA_BUNDLE")
  if (nzchar(ca_bundle)) curl::handle_setopt(handle, cainfo = ca_bundle)
  for (row in seq_len(nrow(sources))) {
    file <- destination[row]
    if (file.exists(file) && !refresh) next
    part <- paste0(file, ".part")
    curl::curl_download(sources$url[row], part, handle = handle)
    if (!file.rename(part, file)) stop("Could not store beta input: ", file)
  }
  invisible(destination)
}

capital_price_history <- function(file, ticker) {
  reply <- jsonlite::fromJSON(file, simplifyVector = FALSE)$chart
  if (length(reply$result) != 1L || !is.null(reply$error)) {
    stop("No price history returned for ", ticker)
  }
  x <- reply$result[[1L]]
  if (!identical(x$meta$symbol, ticker) || !identical(x$meta$currency, "USD")) {
    stop("Unexpected price symbol or currency for ", ticker)
  }
  trading_date <- function(timestamp) {
    as.Date(as.POSIXct(timestamp, origin = "1970-01-01", tz = "UTC"),
            tz = "America/New_York")
  }
  result <- data.frame(
    date = trading_date(unlist(x$timestamp)),
    close = as.numeric(unlist(x$indicators$quote[[1L]]$close)),
    adjusted = as.numeric(unlist(x$indicators$adjclose[[1L]]$adjclose))
  )
  if (anyDuplicated(result$date) || any(!is.finite(result$close)) ||
      any(!is.finite(result$adjusted)) || any(result$close <= 0) ||
      any(result$adjusted <= 0)) stop("Invalid daily prices for ", ticker)
  result <- result[order(result$date), ]
  distributions <- c(x$events$dividends, x$events$capitalGains)
  cash <- numeric(nrow(result))
  if (length(distributions)) {
    for (event in distributions) {
      session <- match(trading_date(event$date), result$date)
      if (is.na(session) || !is.finite(event$amount) || event$amount < 0) {
        stop("Invalid distribution for ", ticker)
      }
      cash[session] <- cash[session] + event$amount
    }
  }
  gross <- (tail(result$close, -1L) + tail(cash, -1L)) / head(result$close, -1L)
  result$total_return_index <- cumprod(c(1, gross))
  result
}

## ---- capital-beta-returns ----
prepare_capital_beta <- function(raw_dir = capital_beta_raw_dir()) {
  first <- as.Date("2021-03-01")
  cutoff <- as.Date("2026-03-31")
  sources <- capital_beta_sources()
  paths <- setNames(file.path(raw_dir, sources$file), sources$name)
  if (!all(file.exists(paths))) {
    stop("Beta source files are missing. Restore the edition inputs or check the supplied directory.")
  }
  assets <- c("WMT", "MSFT", "HD", "SPY")
  histories <- setNames(lapply(assets, function(ticker) {
    x <- capital_price_history(paths[ticker], ticker)
    x <- x[x$date >= first & x$date <= cutoff, ]
    x[!duplicated(format(x$date, "%Y-%m"), fromLast = TRUE), ]
  }), assets)
  date <- histories$SPY$date
  expected_months <- seq(first, as.Date("2026-03-01"), by = "month")
  stopifnot(identical(format(date, "%Y-%m"), format(expected_months, "%Y-%m")),
            identical(tail(date, 1L), cutoff),
            all(vapply(histories, function(x) identical(x$date, date), logical(1))))

  treasury <- read.csv(paths["Treasury"], na.strings = c("", "."),
                       colClasses = c("character", "numeric", "numeric"))
  treasury$date <- as.Date(treasury$observation_date)
  treasury <- treasury[treasury$date >= first & treasury$date <= cutoff, ]
  treasury <- treasury[order(treasury$date), ]
  cash_rates <- treasury[is.finite(treasury$DGS1MO), ]
  starts <- head(date, -1L)
  rate_rows <- findInterval(as.integer(starts) - 1L, as.integer(cash_rates$date))
  stopifnot(all(rate_rows >= 1L), all(cash_rates$date[rate_rows] < starts),
            max(as.numeric(starts - cash_rates$date[rate_rows])) <= 7)
  rate_for_interval <- cash_rates$DGS1MO[rate_rows] / 100
  elapsed_days <- as.numeric(diff(date))
  risk_free <- rate_for_interval * elapsed_days / 365
  returns <- data.frame(date = tail(date, -1L), interval_start = starts,
                        rate_date = cash_rates$date[rate_rows],
                        days = elapsed_days, annual_treasury_proxy = rate_for_interval,
                        risk_free = risk_free)
  adjusted_return_gap <- setNames(numeric(length(assets)), assets)
  for (ticker in assets) {
    price <- histories[[ticker]]$total_return_index
    returns[[ticker]] <- tail(price, -1L) / head(price, -1L) - 1
    vendor <- histories[[ticker]]$adjusted
    vendor_returns <- tail(vendor, -1L) / head(vendor, -1L) - 1
    adjusted_return_gap[ticker] <- max(abs(vendor_returns - returns[[ticker]]))
  }
  valuation <- treasury[treasury$date == cutoff & is.finite(treasury$DGS10), ]
  stopifnot(nrow(valuation) == 1L)
  quotes <- data.frame(ticker = assets, date = cutoff,
                       close = vapply(histories, function(x) tail(x$close, 1L), numeric(1)),
                       row.names = NULL)
  list(returns = returns, closing_prices = quotes,
       valuation_rate = valuation$DGS10 / 100,
       adjusted_return_gap = adjusted_return_gap)
}

## ---- capital-beta-covariance ----
capital_beta_meat <- function(model, type = c("HC3", "HAC"), lag = 3L) {
  type <- match.arg(type)
  X <- model.matrix(model)
  u <- residuals(model)
  if (type == "HC3") {
    scores <- X * (u / (1 - hatvalues(model)))
    middle <- crossprod(scores)
  } else {
    scores <- X * u
    n <- nrow(X)
    stopifnot(lag >= 0L, lag < n)
    middle <- crossprod(scores)
    for (j in seq_len(lag)) {
      cross_lag <- crossprod(scores[(j + 1L):n, , drop = FALSE],
                             scores[seq_len(n - j), , drop = FALSE])
      middle <- middle + (1 - j / (lag + 1)) * (cross_lag + t(cross_lag))
    }
    middle <- middle * n / df.residual(model)
  }
  middle
}

capital_beta_vcov <- function(model, type = c("HC3", "HAC"), lag = 3L) {
  inverse <- solve(crossprod(model.matrix(model)))
  inverse %*% capital_beta_meat(model, type, lag) %*% inverse
}

capital_beta_limits <- function(estimate, se, df) {
  estimate <- unname(estimate)
  se <- unname(se)
  critical <- qt(0.975, df)
  c(estimate = estimate, se = se, lower = estimate - critical * se,
    upper = estimate + critical * se, p = 2 * pt(abs(estimate / se), df, lower.tail = FALSE))
}

capital_beta_interval <- function(model, covariance, coefficient = "excess_market") {
  capital_beta_limits(coef(model)[coefficient], sqrt(covariance[coefficient, coefficient]),
                      df.residual(model))
}

## ---- capital-beta-regression ----
fit_capital_beta <- function(returns, ticker) {
  stopifnot(length(ticker) == 1L, ticker %in% names(returns),
            !is.unsorted(returns$date, strictly = TRUE))
  observations <- data.frame(
    date = returns$date,
    excess_asset = returns[[ticker]] - returns$risk_free,
    excess_market = returns$SPY - returns$risk_free
  )
  fit <- lm(excess_asset ~ excess_market, data = observations)
  list(
    model = fit,
    data = observations,
    hc3 = capital_beta_interval(fit, capital_beta_vcov(fit, "HC3")),
    hac = capital_beta_interval(fit, capital_beta_vcov(fit, "HAC")),
    classical = capital_beta_interval(fit, vcov(fit))
  )
}

## ---- capital-beta-diagnostics ----
diagnose_capital_beta <- function(estimate) {
  fit <- estimate$model
  observations <- estimate$data
  cooks <- cooks.distance(fit)
  influential <- which.max(cooks)
  omitted <- lm(excess_asset ~ excess_market, data = observations[-influential, ])
  observations$later <- seq_len(nrow(observations)) > floor(nrow(observations) / 2)
  split <- lm(excess_asset ~ excess_market * later, data = observations)
  slope_change <- capital_beta_interval(
    split, capital_beta_vcov(split, "HC3"), "excess_market:laterTRUE"
  )
  list(
    r_squared = summary(fit)$r.squared,
    alpha = unname(coef(fit)[1]),
    bp_p = unname(lmtest::bptest(fit)$p.value),
    bg3_p = unname(lmtest::bgtest(fit, order = 3)$p.value),
    influential_month = format(observations$date[influential], "%Y-%m"),
    cooks_distance = unname(cooks[influential]),
    beta_without_month = coef(omitted)[["excess_market"]],
    second_half_slope = coef(split)[["excess_market"]] + slope_change[["estimate"]],
    first_half_slope = coef(split)[["excess_market"]],
    slope_change = slope_change[["estimate"]],
    slope_change_se = slope_change[["se"]],
    stability_p = slope_change[["p"]]
  )
}

## ---- capital-beta-wacc ----
capital_beta_wacc <- function(interval, risk_free, market_premium, equity_weight,
                              debt_cost, marginal_tax_rate) {
  stopifnot(is.finite(risk_free), is.finite(market_premium), market_premium >= 0,
            is.finite(equity_weight), equity_weight >= 0, equity_weight <= 1,
            is.finite(debt_cost), is.finite(marginal_tax_rate),
            marginal_tax_rate >= 0, marginal_tax_rate <= 1)
  beta <- unname(interval[c("lower", "estimate", "upper")])
  stopifnot(all(is.finite(beta)), !is.unsorted(beta))
  cost_equity <- risk_free + beta * market_premium
  wacc <- equity_weight * cost_equity +
    (1 - equity_weight) * debt_cost * (1 - marginal_tax_rate)
  data.frame(point = c("Lower", "Estimate", "Upper"), beta, cost_equity, wacc)
}

## ---- capital-beta-sufficient ----
summarize_capital_beta_fit <- function(fit) {
  X <- model.matrix(fit)
  y <- model.response(model.frame(fit))
  list(
    n = nrow(X),
    xtx = crossprod(X),
    xty = drop(crossprod(X, y)),
    yty = sum(y^2),
    meat_hc3 = capital_beta_meat(fit, "HC3"),
    meat_hac = capital_beta_meat(fit, "HAC")
  )
}

replay_capital_beta_fit <- function(statistics) {
  coefficients <- solve(statistics$xtx, statistics$xty)
  df <- statistics$n - length(coefficients)
  inverse <- solve(statistics$xtx)
  rss <- statistics$yty - sum(coefficients * statistics$xty)
  tss <- statistics$yty - statistics$xty[["(Intercept)"]]^2 / statistics$n
  hc3_cov <- inverse %*% statistics$meat_hc3 %*% inverse
  hac_cov <- inverse %*% statistics$meat_hac %*% inverse
  classical_cov <- (rss / df) * inverse
  slope <- coefficients[["excess_market"]]
  interval <- function(v) capital_beta_limits(slope, sqrt(v[2L, 2L]), df)
  list(hc3 = interval(hc3_cov), hac = interval(hac_cov),
       classical = interval(classical_cov), alpha = coefficients[["(Intercept)"]],
       r_squared = 1 - rss / tss, n = statistics$n, df = df)
}

## ---- capital-beta-snapshot ----
capital_beta_snapshot <- function(raw_dir = capital_beta_raw_dir()) {
  market <- prepare_capital_beta(raw_dir)
  returns <- market$returns
  candidates <- c("WMT", "MSFT", "HD")
  fits <- setNames(lapply(candidates, function(ticker) {
    full <- fit_capital_beta(returns, ticker)
    recent <- fit_capital_beta(tail(returns, 36L), ticker)
    list(full = summarize_capital_beta_fit(full$model),
         recent = summarize_capital_beta_fit(recent$model),
         diagnostics = diagnose_capital_beta(full))
  }), candidates)

  list(
    closing_prices = market$closing_prices,
    valuation_rate = market$valuation_rate,
    first_return_date = min(returns$date),
    last_return_date = max(returns$date),
    adjusted_return_gap = market$adjusted_return_gap,
    fits = fits
  )
}

capital_beta_replay <- function(snapshot) {
  snapshot$estimates <- lapply(snapshot$fits, function(fit) {
    list(full = replay_capital_beta_fit(fit$full),
         recent = replay_capital_beta_fit(fit$recent),
         diagnostics = fit$diagnostics)
  })
  snapshot$fits <- NULL
  snapshot
}
