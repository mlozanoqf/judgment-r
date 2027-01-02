# Evaluate the grid and forecast combination at annual origins using only
# candidate errors from blocks that have ended by the current origin.
historical_validation <- function(pretest, tree_grid, nnet_grid, seeds, methods) {
  horizon <- 12L
  first_origin <- 72L
  stopifnot(nrow(pretest) > first_origin,
            (nrow(pretest) - first_origin) %% horizon == 0L,
            identical(pretest$date, seq(pretest$date[1L], tail(pretest$date, 1L), by = "month")))
  origins <- seq(first_origin, nrow(pretest) - horizon, by = horizon)
  tree_sse <- matrix(NA_real_, nrow = length(origins), ncol = nrow(tree_grid))
  network_sse <- array(NA_real_, dim = c(length(origins), nrow(nnet_grid), length(seeds)))
  forecast_blocks <- vector("list", length(origins))
  decisions <- vector("list", length(origins))

  settings <- function(matured) {
    if (!length(matured)) {
      return(c(tree = which(tree_grid$cp == .01),
               network = which(nnet_grid$size == 3L & nnet_grid$decay == .001)))
    }
    tree_loss <- sqrt(colSums(tree_sse[matured, , drop = FALSE]) /
                        (horizon * length(matured)))
    network_loss <- sqrt(apply(network_sse[matured, , , drop = FALSE], 2:3, sum) /
                           (horizon * length(matured)))
    c(tree = which.min(tree_loss), network = which.min(rowMeans(network_loss)))
  }

  choose_blend <- function(completed) {
    earlier <- bind_rows(forecast_blocks[completed])
    validation_blends(as.matrix(select(earlier, all_of(methods))), earlier$actual)
  }

  for (j in seq_along(origins)) {
    origin <- origins[j]
    completed <- which(origins + horizon <= origin)
    stopifnot(identical(completed, seq_len(j - 1L)))
    chosen <- settings(completed)
    rule <- if (length(completed)) choose_blend(completed) else NULL

    train <- pretest[seq_len(origin), ]
    holdout <- pretest[origin + seq_len(horizon), ]
    known <- select(holdout, -sales)
    stopifnot(max(train$date) < min(known$date))
    tree <- vapply(tree_grid$cp, function(cp) {
      predict(fit_tree_at_origin(train, cp), newdata = known)
    }, numeric(horizon))
    network <- lapply(seq_len(nrow(nnet_grid)), function(i) {
      fits <- fit_networks_at_origin(train, nnet_grid$size[i], nnet_grid$decay[i], seeds)
      predict_networks(fits, known)
    })
    classical <- fpp3_predictions(train, known$date)
    arima <- forecast::forecast(fit_forecast_arima(train), h = horizon)$mean
    forecasts <- cbind(classical,
      "Linear regression" = as.numeric(predict(lm(ols_formula, data = train), newdata = known)),
      "Regression tree" = tree[, chosen["tree"]],
      "Neural network" = rowMeans(network[[chosen["network"]]]),
      "forecast ARIMA" = as.numeric(arima))[, methods, drop = FALSE]
    selected <- if (length(completed)) {
      rowMeans(forecasts[, rule$rules[[rule$winner]], drop = FALSE])
    } else {
      rep(NA_real_, horizon)
    }

    # These outcomes can enter settings and membership only at later origins.
    tree_sse[j, ] <- colSums((holdout$sales - tree)^2)
    network_sse[j, , ] <- t(vapply(network, function(pred) {
      colSums((holdout$sales - pred)^2)
    }, numeric(length(seeds))))
    score_through <- if (length(completed)) pretest$date[origins[max(completed)] + horizon] else as.Date(NA)
    forecast_blocks[[j]] <- bind_cols(tibble(
      origin = max(train$date), date = holdout$date, actual = holdout$sales,
      score_through = score_through, all_average = rowMeans(forecasts), selected_average = selected),
      as_tibble(forecasts))
    decisions[[j]] <- tibble(
      origin = max(train$date), training_months = nrow(train),
      block_start = min(holdout$date), block_end = max(holdout$date),
      score_through = score_through, completed_blocks = length(completed),
      tree_cp = tree_grid$cp[chosen["tree"]], nnet_size = nnet_grid$size[chosen["network"]],
      nnet_decay = nnet_grid$decay[chosen["network"]],
      selected_rule = if (length(completed)) rule$winner else "Calibration",
      members = if (length(completed)) paste(rule$rules[[rule$winner]], collapse = ", ") else "",
      seasonal_rmse = metric_tbl(holdout$sales, forecasts[, "Seasonal naive"])$rmse,
      all_rmse = metric_tbl(holdout$sales, rowMeans(forecasts))$rmse,
      selected_rmse = if (length(completed)) metric_tbl(holdout$sales, selected)$rmse else NA_real_)
  }
  by_origin <- bind_rows(decisions)
  block_forecasts <- bind_rows(forecast_blocks)
  stopifnot(!anyDuplicated(block_forecasts$date),
            all(block_forecasts$origin < block_forecasts$date),
            all(by_origin$score_through[-1L] <= by_origin$origin[-1L]),
            tail(block_forecasts$date, 1L) == tail(pretest$date, 1L))
  past <- seq_along(origins)
  final <- settings(past)
  list(by_origin = by_origin, block_forecasts = block_forecasts,
       final_blend = choose_blend(past), final_cp = tree_grid$cp[final["tree"]],
       final_network = nnet_grid[final["network"], ],
       tree_sse = tree_sse, network_sse = network_sse)
}

# Replay membership decisions using only predictions archived at past origins.
# The last row describes selection. No test outcome is supplied to this function.
compare_sign_rules <- function(history, methods) {
  origins <- unique(history$origin)
  stopifnot(length(origins) >= 2L, all(diff(origins) > 0),
            !anyDuplicated(history$date), all(history$origin < history$date),
            all(table(history$origin) == 12L), all(diff(history$date) > 0))
  forecasts <- as.matrix(history[, methods])
  y <- history$actual
  bind_rows(lapply(seq_along(origins), function(j) {
    closed <- history$origin <= origins[j]
    decision <- max(history$date[closed])
    later <- history$origin == decision
    stopifnot(sum(closed) == j * 12L, all(history$date[later] > decision),
              sum(later) == if (j < length(origins)) 12L else 0L)
    bind_rows(lapply(c(TRUE, FALSE), function(screen) {
      choice <- validation_blends(forecasts[closed, , drop = FALSE],
                                  y[closed], require_majority = screen)
      members <- choice$rules[[choice$winner]]
      next_rmse <- NA_real_
      if (any(later)) {
        projection <- rowMeans(forecasts[later, members, drop = FALSE])
        if (screen) stopifnot(isTRUE(all.equal(
          unname(projection), unname(history$selected_average[later]), tolerance = 1e-10)))
        next_rmse <- metric_tbl(y[later], projection)$rmse
      }
      tibble(origin = decision, months_used = sum(closed),
             require_majority = screen, members = paste(members, collapse = " + "),
             selection_rmse = min(choice$scores$rmse), next_rmse = next_rmse)
    }))
  }))
}
