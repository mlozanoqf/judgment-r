## ---- ml-metric-functions ----
metric_tbl <- function(actual, pred) {
  stopifnot(length(actual) == length(pred), length(actual) > 0,
            all(is.finite(actual) & actual > 0), all(is.finite(pred)))
  residuals <- actual - pred
  pct_error <- residuals / actual

  tibble(
    me = mean(residuals),
    rmse = sqrt(mean(residuals^2)),
    mae = mean(abs(residuals)),
    mape = 100 * mean(abs(pct_error)),
    mpe = 100 * mean(pct_error)
  )
}

validation_row <- function(model, family, setting, actual, pred) {
  bind_cols(
    tibble(model = model, family = family, setting = setting),
    metric_tbl(actual, pred)
  )
}

forecast_error_tbl <- function(model, sample, pred) {
  stopifnot(length(pred) == nrow(sample), all(is.finite(pred)))
  sample |>
    transmute(model = model, date, actual = sales, pred = as.numeric(pred),
              error = actual - pred, error_pct = error / actual)
}

## ---- ml-nnet-functions ----
fit_nnet_regression <- function(train_data, size, decay, seed = 13) {
  frame <- stats::model.frame(ml_formula, data = train_data,
                              na.action = stats::na.fail,
                              drop.unused.levels = TRUE)
  terms <- stats::terms(frame)
  design <- stats::model.matrix(terms, frame)
  x <- design[, -1, drop = FALSE]

  center <- apply(x, 2, mean)
  scale <- apply(x, 2, sd)
  scale[is.na(scale) | scale == 0] <- 1

  x_scaled <- sweep(sweep(x, 2, center, "-"), 2, scale, "/")

  y_center <- mean(train_data$sales)
  y_scale <- sd(train_data$sales)
  if (is.na(y_scale) || y_scale == 0) y_scale <- 1

  set.seed(seed)
  fit <- nnet::nnet(
    x = x_scaled,
    y = (train_data$sales - y_center) / y_scale,
    size = size,
    decay = decay,
    linout = TRUE,
    trace = FALSE,
    maxit = 1000
  )

  list(
    fit = fit,
    predictor_terms = stats::delete.response(terms),
    factor_levels = stats::.getXlevels(terms, frame),
    contrasts = attr(design, "contrasts"),
    columns = colnames(x),
    center = center,
    scale = scale,
    y_center = y_center,
    y_scale = y_scale
  )
}

predict_nnet_regression <- function(object, new_data) {
  frame <- stats::model.frame(object$predictor_terms, data = new_data,
                              xlev = object$factor_levels,
                              na.action = stats::na.fail)
  design <- stats::model.matrix(object$predictor_terms, frame,
                                contrasts.arg = object$contrasts)
  x <- design[, object$columns, drop = FALSE]
  x_scaled <- sweep(sweep(x, 2, object$center, "-"), 2, object$scale, "/")

  as.numeric(predict(object$fit, x_scaled)) * object$y_scale + object$y_center
}

## ---- ml-origin-forecast-functions ----
fit_tree_at_origin <- function(train, cp) {
  rpart::rpart(ml_formula, data = train, method = "anova",
               control = rpart::rpart.control(cp = cp, minsplit = 8, xval = 0))
}

fit_networks_at_origin <- function(train, size, decay, seeds) {
  lapply(seeds, function(seed) fit_nnet_regression(train, size, decay, seed))
}

predict_networks <- function(fits, future) {
  vapply(fits, predict_nnet_regression, numeric(nrow(future)), new_data = future)
}

fit_forecast_arima <- function(train) {
  sales <- tk_ts(select(train, date, sales),
                 start = c(year(train$date[1]), month(train$date[1])), freq = 12)
  forecast::auto.arima(sales)
}

fpp3_predictions <- function(train, future_dates) {
  monthly <- as_tsibble(transmute(train, date = yearmonth(date), sales), index = date)
  restore_nnar_state(ml_chapter_dir)
  fits <- model(monthly, "Seasonal naive" = SNAIVE(sales), "ETS" = ETS(sales),
                "fable ARIMA" = ARIMA(sales, stepwise = FALSE, approx = FALSE),
                "NNAR" = NNETAR(sales))
  fc <- fabletools::forecast(fits, h = length(future_dates)) |>
    as_tibble() |>
    transmute(model = .model, date = as.Date(date), pred = .mean)
  aligned_forecasts(fc, future_dates)
}

## ---- ml-ensemble-functions ----
aligned_forecasts <- function(forecasts, dates) {
  by_model <- split(forecasts, forecasts$model)
  predictions <- lapply(by_model, function(x) {
    stopifnot(nrow(x) == length(dates), !anyDuplicated(x$date),
              setequal(x$date, dates), all(is.finite(x$pred)))
    x$pred[match(dates, x$date)]
  })
  do.call(cbind, predictions)
}

score_forecasts <- function(predictions, actual) {
  bind_rows(lapply(colnames(predictions), function(model) {
    bind_cols(tibble(model = model), metric_tbl(actual, predictions[, model]))
  }))
}

validation_blends <- function(predictions, actual, require_majority = TRUE) {
  stopifnot(nrow(predictions) > 0L, nrow(predictions) %% 12L == 0L,
            length(actual) == nrow(predictions))
  rmse <- function(pred) sqrt(mean((actual - pred)^2))
  individual <- apply(predictions, 2, rmse)
  members <- names(individual)[which.min(individual)]
  current <- predictions[, members]
  steps <- tibble(base = character(), candidate = character(), opposite = integer(),
                  trial_rmse = numeric(), added = logical())

  repeat {
    remaining <- setdiff(colnames(predictions), members)
    if (!length(remaining)) break
    e_current <- actual - current
    opposite <- vapply(remaining, function(candidate) {
      sum(e_current * (actual - predictions[, candidate]) < 0)
    }, integer(1))
    trial <- vapply(remaining, function(candidate) {
      rmse(rowMeans(predictions[, c(members, candidate), drop = FALSE]))
    }, numeric(1))
    frequent <- opposite > length(actual) / 2
    eligible <- which((!require_majority | frequent) & trial < rmse(current))
    added <- rep(FALSE, length(remaining))
    if (length(eligible)) added[eligible[which.min(trial[eligible])]] <- TRUE
    steps <- bind_rows(steps, tibble(base = paste(members, collapse = " + "),
                      candidate = remaining, opposite = unname(opposite),
                      trial_rmse = unname(trial), added = added))
    if (!any(added)) break
    members <- c(members, remaining[added])
    current <- rowMeans(predictions[, members, drop = FALSE])
  }

  rules <- list("All eligible" = colnames(predictions))
  if (length(members) >= 2L) rules[["Complementary"]] <- members
  combined <- apply_blends(predictions, rules)
  scores <- score_forecasts(combined, actual)
  winner <- scores$model[which.min(scores$rmse)]
  list(rules = rules, scores = scores, winner = winner, path = steps,
       start = names(individual)[which.min(individual)])
}

apply_blends <- function(predictions, rules) {
  do.call(cbind, lapply(rules, function(members) {
    rowMeans(predictions[, members, drop = FALSE])
  }))
}

## ---- ml-plot-windows ----
plot_ml_windows <- function(data, windows, zoom = FALSE) {
  if (zoom) data <- filter(data, date >= windows$train[length(windows$train) - 11L])
  ggplot(data, aes(date, sales)) +
    annotate("rect", xmin = windows$validation[1], xmax = windows$test[1],
             ymin = -Inf, ymax = Inf, alpha = 0.15, fill = "purple") +
    annotate("rect", xmin = windows$test[1], xmax = max(windows$test) %m+% months(1),
             ymin = -Inf, ymax = Inf, alpha = 0.25, fill = "pink") +
    geom_line(color = "black", linewidth = 0.5) +
    geom_point(color = "black", alpha = 0.7, size = 1.7) +
    judgment_figure_theme() +
    scale_x_date(date_breaks = if (zoom) "6 months" else "1 year",
                 date_labels = if (zoom) "%b %Y" else "%Y") +
    labs(x = "Date", y = "Sales (USD millions)",
         caption = "Unshaded: initial training. Purple: validation. Pink: common test.") +
    scale_y_continuous(labels = scales::label_number())
}
