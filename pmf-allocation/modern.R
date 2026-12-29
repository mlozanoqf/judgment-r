monthly_minimum_variance <- function(covariance, lower = 0.05, upper = 0.40) {
  n <- ncol(covariance)
  weights <- quadprog::solve.QP(2 * covariance, numeric(n),
    cbind(rep(1, n), diag(n), -diag(n)), c(1, rep(lower, n), rep(-upper, n)),
    meq = 1L)$solution
  stopifnot(abs(sum(weights) - 1) < 1e-9,
            all(weights >= lower - 1e-9), all(weights <= upper + 1e-9))
  weights
}

modern_allocation <- function(panel, fee_rate = 0.001, shrinkage = 0.25, lookback = 252L) {
  calendar <- panel$calendar
  returns <- panel$returns
  dates <- c(calendar$start[1L], calendar$date)
  return_count <- nrow(returns)
  eligible <- which(calendar$one_session)
  new_month <- which(!duplicated(format(dates, "%Y-%m")))
  rebalance <- new_month[new_month > 1L & dates[new_month] >= as.Date("2019-01-01")]
  stopifnot(length(rebalance) > 1L, all(rebalance <= return_count))
  methods <- c("Equal weights", "Sample minimum variance", "Shrinkage minimum variance")
  asset_count <- ncol(returns)
  positions <- matrix(0, 3L, asset_count, dimnames = list(methods, colnames(returns)))
  wealth <- setNames(rep(1, 3L), methods)
  gross <- matrix(NA_real_, return_count, 3L, dimnames = list(NULL, methods))
  transactions <- vector("list", length(rebalance))
  first_rebalance <- min(rebalance)

  for (t in seq.int(first_rebalance, return_count)) {
    if (t > first_rebalance) {
      # Return row t - 1 ends on the date on which the holdings are about to change.
      before <- sweep(positions, 2L, 1 + returns[t - 1L, ], "*")
      gross[t - 1L, ] <- rowSums(before) / wealth - 1
    } else {
      before <- positions
    }

    at_trade <- match(t, rebalance)
    if (!is.na(at_trade)) {
      prior <- if (t == first_rebalance) wealth else rowSums(before)
      pre_weights <- before / prior
      # Target is locked at the preceding common close, before the execution session.
      history <- tail(eligible[eligible <= t - 2L], lookback)
      stopifnot(length(history) == lookback, calendar$date[max(history)] < dates[t])
      sample <- stats::cov(returns[history, , drop = FALSE])
      regularized <- (1 - shrinkage) * sample + shrinkage * diag(diag(sample))
      target <- rbind(rep(1 / asset_count, asset_count), monthly_minimum_variance(sample),
                      monthly_minimum_variance(regularized))
      predicted <- sqrt(252 * c(drop(t(target[1L, ]) %*% sample %*% target[1L, ]),
                                 drop(t(target[2L, ]) %*% sample %*% target[2L, ]),
                                 drop(t(target[3L, ]) %*% regularized %*% target[3L, ])))
      cost_fraction <- vapply(seq_len(nrow(target)), function(j) {
        stats::uniroot(function(remaining) {
          total_traded <- sum(abs(remaining * target[j, ] - pre_weights[j, ]))
          remaining + fee_rate * total_traded - 1
        }, interval = c(0, 1), tol = 1e-13)$root
      }, numeric(1))
      positions <- target * (prior * cost_fraction)
      traded <- rowSums(abs(positions - before)) / prior
      stopifnot(max(abs(1 - cost_fraction - fee_rate * traded)) < 1e-10)
      turnover <- rowSums(abs(target - pre_weights)) / 2
      transactions[[at_trade]] <- data.frame(
        method = methods, date = dates[t], information_date = dates[t - 1L],
        window_start = calendar$start[min(history)], window_end = calendar$date[max(history)],
        predicted = predicted, turnover = turnover, traded = traded,
        wealth_before = prior, wealth_after = rowSums(positions),
        setNames(as.data.frame(pre_weights), paste("pre", colnames(returns))),
        setNames(as.data.frame(target), paste("target", colnames(returns))),
        check.names = FALSE)
    } else {
      positions <- before
    }
    wealth <- rowSums(positions)
  }

  gross[return_count, ] <- rowSums(sweep(positions, 2L, 1 + returns[return_count, ], "*")) /
    wealth - 1
  end_wealth <- wealth * (1 + gross[return_count, ])
  valid_eval <- eligible[eligible >= first_rebalance]
  years <- as.numeric(tail(dates, 1L) - dates[first_rebalance]) / 365.2425
  trades <- do.call(rbind, transactions)
  later_trades <- trades[trades$date > dates[first_rebalance], ]
  summary <- data.frame(
    method = methods, predicted = vapply(methods, function(m) mean(trades$predicted[trades$method == m]), 0.0),
    realized = apply(gross[valid_eval, , drop = FALSE], 2, stats::sd) * sqrt(252),
    turnover = vapply(methods, function(m) mean(later_trades$turnover[later_trades$method == m]), 0.0),
    cagr = end_wealth^(1 / years) - 1, wealth = 100 * end_wealth, row.names = NULL)
  audit_date <- max(later_trades$date)
  list(summary = summary, witness = trades[trades$date == audit_date, ],
       calendar = data.frame(start = dates[first_rebalance], end = tail(dates, 1L),
                             marks = length(dates), single_session = length(eligible),
                             trade_dates = length(rebalance), evaluation_returns = length(valid_eval)),
       trades = trades)
}
