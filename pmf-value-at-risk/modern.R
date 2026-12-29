empirical_tail <- function(losses, confidence) {
  order_descending <- sort(losses, decreasing = TRUE)
  n <- length(order_descending)
  mass <- round(n * (1 - confidence), 10)
  full <- floor(mass)
  remaining <- mass - full
  threshold <- order_descending[n - ceiling(confidence * n) + 1L]
  expected_shortfall <- (sum(order_descending[seq_len(full)]) +
    remaining * order_descending[full + 1L]) / mass
  c(VaR = threshold, ES = expected_shortfall)
}

modern_risk <- function(panel, weights, notional = 10000, window = 500L) {
  rows <- which(panel$calendar$one_session)
  calendar <- panel$calendar[rows, , drop = FALSE]
  losses <- -notional * panel$returns[rows, , drop = FALSE] %*% weights
  confidence <- c(0.99, 0.975)
  portfolios <- colnames(weights)
  forecast_rows <- seq.int(window + 1L, nrow(losses))
  forecast <- do.call(rbind, lapply(portfolios, function(portfolio) {
    do.call(rbind, lapply(confidence, function(level) {
      statistics <- vapply(forecast_rows, function(i) {
        empirical_tail(losses[seq.int(i - window, i - 1L), portfolio], level)
      }, setNames(numeric(2L), c("VaR", "ES")))
      data.frame(portfolio = portfolio, level = level,
        first_mark = calendar$start[forecast_rows - window],
        first_return = calendar$date[forecast_rows - window],
        last_return = calendar$date[forecast_rows - 1L],
        preceding_close = calendar$start[forecast_rows], date = calendar$date[forecast_rows],
        VaR = statistics["VaR", ], ES = statistics["ES", ],
        realized = losses[forecast_rows, portfolio], row.names = NULL)
    }))
  }))
  stopifnot(all(forecast$last_return <= forecast$preceding_close),
            all(forecast$preceding_close < forecast$date), all(forecast$ES >= forecast$VaR))

  forecast$excess <- forecast$realized - forecast$VaR
  march <- forecast$date >= as.Date("2020-03-01") & forecast$date <= as.Date("2020-03-31")
  summary <- do.call(rbind, lapply(portfolios, function(p) {
    do.call(rbind, lapply(confidence, function(level) {
      block <- forecast[forecast$portfolio == p & forecast$level == level, ]
      march_block <- block[format(block$date, "%Y-%m") == "2020-03", ]
      problem <- block[block$excess > 0, ]
      worst <- problem[which.max(problem$excess), ]
      data.frame(portfolio = p, level = level, forecast_count = nrow(block),
        exceedances = nrow(problem), march_count = nrow(march_block),
        march_exceedances = sum(march_block$excess > 0),
        average_excess = mean(problem$excess), largest_excess = max(problem$excess),
        worst_date = worst$date, worst_loss = worst$realized, worst_VaR = worst$VaR)
    }))
  }))
  last <- forecast[forecast$date == max(forecast$date), ]
  first_march <- min(forecast$date[march])
  worst_march <- forecast[march & forecast$portfolio == portfolios[1L] &
                           forecast$level == confidence[1L], ]
  worst_march <- worst_march[which.max(worst_march$realized), ]
  march_index <- match(worst_march$date, calendar$date)
  march_window <- seq.int(march_index - window, march_index - 1L)
  tail_size <- ceiling(round(window * (1 - confidence[1L]), 10))
  march_tail <- do.call(rbind, lapply(portfolios, function(portfolio) {
    ordered_rows <- order(losses[march_window, portfolio], decreasing = TRUE)
    largest <- march_window[ordered_rows[seq_len(tail_size)]]
    data.frame(portfolio = portfolio, rank = seq_along(largest),
      first_close = calendar$start[largest], last_close = calendar$date[largest],
      loss = losses[largest, portfolio], row.names = NULL)
  }))
  list(latest = last, march = forecast[forecast$date == worst_march$date, ],
       march_first = first_march, evaluation_start = min(forecast$date),
       summary = summary, coverage = panel$coverage,
       calendar = data.frame(first = panel$calendar$start[1L], last = max(panel$calendar$date),
                             marks = nrow(panel$calendar) + 1L, eligible_returns = length(rows)),
       forecasts = forecast, march_tail = march_tail)
}

historical_risk_weights <- function(data_path) {
  original <- utils::read.table(data_path, header = TRUE)
  levels <- with(original, cbind(DJIA, FTSE100 * USDGBP, CAC40 / EURUSD, Nikkei / YENUSD))
  returns <- levels[2:501, ] / levels[1:500, ] - 1
  covariance <- stats::cov(returns)
  minimum <- solve(covariance, rep(1, ncol(covariance)))
  cbind("Original weights" = c(0.4, 0.3, 0.1, 0.2), "2008 minimum variance" = minimum / sum(minimum))
}
