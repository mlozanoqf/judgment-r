## ---- ml-get-data ----
beer <- read_forecast_sales(ml_chapter_dir)
windows <- forecast_windows(beer$date)


## ---- ml-first-observations ----
head(beer)


## ---- ml-rename-sales ----
beer <- beer |>
  rename(sales = price)

tail(beer)


## ---- validation-test-windows ----
ml_plots[["validation-test-windows"]] <- plot_ml_windows(beer, windows, zoom = FALSE)
ml_plots[["validation-test-windows"]]


## ---- validation-test-zoom ----
ml_plots[["validation-test-zoom"]] <- plot_ml_windows(beer, windows, zoom = TRUE)
ml_plots[["validation-test-zoom"]]


## ---- ml-calendar-signature ----
beer_aug <- beer |>
  tk_augment_timeseries_signature()

tail(beer_aug)


## ---- ml-signature-names ----
colnames(beer_aug)


## ---- ml-feature-decisions ----
selected_ml_columns <- c("sales", "index.num", "year", "month.lbl")

feature_decisions <- tibble(variable = colnames(beer_aug)) |>
  mutate(
    decision = case_when(
      variable == "sales" ~ "Target",
      variable %in% selected_ml_columns ~ "Keep",
      TRUE ~ "Drop"
    ),
    reason = case_when(
      variable == "sales" ~ "Value we want to forecast.",
      variable == "index.num" ~ "Numeric trend over time.",
      variable == "year" ~ "Year predictor for tree/network; omitted from OLS. Dates define the split.",
      variable == "month.lbl" ~ "Monthly seasonal factor.",
      variable == "date" ~ "Raw Date object; useful for plots; excluded as a direct predictor here.",
      variable == "symbol" ~ "Constant because there is only one series.",
      variable %in% c("hour", "minute", "second", "hour12", "am.pm") ~
        "Intraday information; irrelevant for monthly observations.",
      variable %in% c("day", "wday", "wday.xts", "wday.lbl", "mday",
                      "qday", "yday", "mweek", "week", "week.iso",
                      "week2", "week3", "week4", "mday7") ~
        "Daily or weekly calendar artifact for monthly data.",
      TRUE ~ "Redundant with the retained trend or monthly seasonality variables."
    )
  )


## ---- ml-select-features ----
beer_clean <- beer_aug |>
  select(date, all_of(selected_ml_columns)) |>
  mutate_if(is.ordered, ~ as.character(.) |> as.factor())

head(beer_clean)


## ---- ml-sample-split ----
train_tbl <- filter(beer_clean, date %in% windows$train)
valid_tbl <- filter(beer_clean, date %in% windows$validation)
test_tbl <- filter(beer_clean, date %in% windows$test)
stopifnot(identical(train_tbl$date, windows$train),
          identical(valid_tbl$date, windows$validation),
          identical(test_tbl$date, windows$test))


## ---- ml-validate-linear ----
ml_formula <- sales ~ index.num + year + month.lbl
# Each formula uses only calendar information as predictors.
ols_formula <- sales ~ index.num + month.lbl

fit_lm_valid <- lm(ols_formula, data = train_tbl)
pred_lm_valid <- as.numeric(predict(fit_lm_valid, newdata = valid_tbl))

lm_validation <- validation_row(
  model = "Linear regression",
  family = "Linear regression",
  setting = "one time trend + monthly indicators",
  actual = valid_tbl$sales,
  pred = pred_lm_valid
)


## ---- ml-validate-tree ----
tree_grid <- tibble(cp = c(0.001, 0.005, 0.01, 0.02, 0.05))
tree_valid_runs <- lapply(tree_grid$cp, function(cp) {
  fit <- fit_tree_at_origin(train_tbl, cp)
  as.numeric(predict(fit, newdata = valid_tbl))
})
tree_validation <- bind_rows(lapply(seq_along(tree_valid_runs), function(i) {
  validation_row("Regression tree", "Regression tree",
                 paste0("cp = ", tree_grid$cp[i]), valid_tbl$sales, tree_valid_runs[[i]])
}))
tree_choice <- which.min(tree_validation$rmse)
best_tree <- tree_validation[tree_choice, ]
best_cp <- tree_grid$cp[tree_choice]
pred_tree_valid <- tree_valid_runs[[tree_choice]]


## ---- ml-validate-network ----
nnet_grid <- expand.grid(size = c(1L, 3L, 5L), decay = c(0, 0.001, 0.01))
nnet_seeds <- c(13L, 23L, 100L, 137L, 241L)
nnet_valid_runs <- lapply(seq_len(nrow(nnet_grid)), function(i) {
  fits <- fit_networks_at_origin(train_tbl, nnet_grid$size[i], nnet_grid$decay[i], nnet_seeds)
  predict_networks(fits, valid_tbl)
})
nnet_validation <- bind_rows(lapply(seq_along(nnet_valid_runs), function(i) {
  predictions <- nnet_valid_runs[[i]]
  run_rmse <- sqrt(colMeans((valid_tbl$sales - predictions)^2))
  bind_cols(nnet_grid[i, ], tibble(mean_rmse = mean(run_rmse), sd_rmse = sd(run_rmse),
    average_rmse = metric_tbl(valid_tbl$sales, rowMeans(predictions))$rmse))
}))
nnet_choice <- which.min(nnet_validation$mean_rmse)
best_nnet <- nnet_validation[nnet_choice, ]
best_nnet_size <- best_nnet$size
best_nnet_decay <- best_nnet$decay
pred_nnet_valid <- rowMeans(nnet_valid_runs[[nnet_choice]])


## ---- ml-validation-leaderboard ----
validation_leaderboard <- bind_rows(lm_validation, tree_validation) |>
  arrange(rmse)


## ---- ml-validation-pool ----
# These eight methods are fixed before computing the ensemble scores.
eligible_methods <- c("Seasonal naive", "ETS", "fable ARIMA", "NNAR",
                      "Linear regression", "Regression tree", "Neural network",
                      "forecast ARIMA")
valid_classical <- fpp3_predictions(train_tbl, valid_tbl$date)
valid_arima <- forecast::forecast(fit_forecast_arima(train_tbl), h = 12)$mean
valid_predictions <- cbind(valid_classical, "Linear regression" = pred_lm_valid,
  "Regression tree" = pred_tree_valid, "Neural network" = pred_nnet_valid,
  "forecast ARIMA" = as.numeric(valid_arima))[, eligible_methods, drop = FALSE]
validation_individual <- score_forecasts(valid_predictions, valid_tbl$sales)


## ---- ml-freeze-blends ----
blend_selection <- validation_blends(valid_predictions, valid_tbl$sales)
validation_blend_scores <- blend_selection$scores
blend_steps <- blend_selection$path

## ---- ml-historical-validation ----
historical <- historical_validation(filter(beer_clean, date <= max(windows$pretest)),
                                    tree_grid, nnet_grid, nnet_seeds, eligible_methods)
historical_origins <- historical$by_origin
historical_predictions <- historical$block_forecasts
frozen_rules <- historical$final_blend$rules
selected_rule <- historical$final_blend$winner
frozen_members <- frozen_rules[[selected_rule]]
stopifnot(max(historical_predictions$date) < min(windows$test))

## ---- ml-sign-sensitivity ----
# Diagnostic only. Neither comparison changes the frozen rules.
pair_errors <- tibble(
  date = valid_tbl$date,
  ets = valid_tbl$sales - valid_predictions[, "ETS"],
  tree = valid_tbl$sales - valid_predictions[, "Regression tree"],
  pair = (ets + tree) / 2, opposite = ets * tree < 0,
  smaller_than_ets = abs(pair) < abs(ets)
)
sign_comparison <- compare_sign_rules(historical_predictions, eligible_methods)
next_block_scores <- sign_comparison |>
  filter(!is.na(next_rmse)) |>
  group_by(require_majority) |>
  summarise(months = 12L * n(), pooled_rmse = sqrt(mean(next_rmse^2)),
            .groups = "drop")
stopifnot(max(sign_comparison$origin) == max(windows$pretest),
          tail(sign_comparison$members[sign_comparison$require_majority], 1) ==
            paste(frozen_members, collapse = " + "),
          all(next_block_scores$months == nrow(historical_predictions) - 12L))

## ---- ml-final-models ----
train_valid_tbl <- bind_rows(train_tbl, valid_tbl)
stopifnot(identical(train_valid_tbl$date, windows$pretest))
test_calendar <- select(test_tbl, date, index.num, year, month.lbl)
fit_lm_final <- lm(ols_formula, data = train_valid_tbl)
pred_lm_test <- as.numeric(predict(fit_lm_final, newdata = test_calendar))

fit_tree_final <- fit_tree_at_origin(train_valid_tbl, historical$final_cp)
pred_tree_test <- as.numeric(predict(fit_tree_final, newdata = test_calendar))

fit_nnet_final <- fit_networks_at_origin(train_valid_tbl, historical$final_network$size,
                                         historical$final_network$decay, nnet_seeds)
nnet_test_runs <- predict_networks(fit_nnet_final, test_calendar)
pred_nnet_test <- rowMeans(nnet_test_runs)


## ---- ml-test-errors ----
ml_errors <- bind_rows(
  forecast_error_tbl("Linear regression", test_tbl, pred_lm_test),
  forecast_error_tbl("Regression tree", test_tbl, pred_tree_test),
  forecast_error_tbl("Neural network", test_tbl, pred_nnet_test)
)


## ---- ml-tree-example ----
leaf <- fit_tree_final$frame
matches <- which(leaf$var == "<leaf>" & abs(leaf$yval - pred_tree_test[1]) < 1e-8)
stopifnot(length(matches) == 1L)
tree_example_node <- as.integer(rownames(leaf)[matches])
tree_path <- rpart::path.rpart(fit_tree_final, nodes = tree_example_node,
                             print.it = FALSE)[[1]][-1]
tree_example_sales <- train_valid_tbl$sales[fit_tree_final$where == matches]
stopifnot(abs(mean(tree_example_sales) - pred_tree_test[1]) < 1e-8)

## ---- fig-transparent-ml-forecasts ----
ml_plots[["fig-transparent-ml-forecasts"]] <- {
  beer |>
    filter(date >= windows$validation[1]) |>
    ggplot(aes(x = yearmonth(date), y = sales)) +
    geom_line(color = "black", linewidth = 0.5) +
    geom_point(color = "black", size = 4, alpha = 0.5) +
    geom_line(aes(y = pred, group = model), color = "red",
              linewidth = 0.85, alpha = 0.68, data = ml_errors) +
    geom_point(aes(y = pred), color = "red", shape = 16,
               size = 3, alpha = 0.68, data = ml_errors) +
    geom_vline(xintercept = max(windows$pretest), linetype = 2) +
    facet_wrap(vars(model), ncol = 1) +
    labs(x = "Date", y = "Sales (USD millions)") +
    scale_y_continuous(labels = scales::label_number()) +
    judgment_figure_theme()
}
ml_plots[["fig-transparent-ml-forecasts"]]

## ---- ml-test-summary ----
ml_summary <- ml_errors |>
  group_by(model) |>
  summarise(
    me = mean(error),
    rmse = sqrt(mean(error^2)),
    mae = mean(abs(error)),
    mape = 100 * mean(abs(error_pct)),
    mpe = 100 * mean(error_pct),
    .groups = "drop"
  ) |>
  arrange(mape)


## ---- ml-best-point-forecasts ----
point_forecast_ml <- ml_errors |>
  group_by(model) |>
  slice_min(abs(error_pct), n = 1, with_ties = FALSE) |>
  ungroup() |>
  select(model, date, actual, pred, error, error_pct)


## ---- ml-arima-series ----
beer_sales_ts <- tk_ts(select(train_valid_tbl, date, sales),
  start = c(year(windows$pretest[1]), month(windows$pretest[1])), freq = 12)
beer_sales_ts


## ---- ml-check-series-index ----
has_timetk_idx(beer_sales_ts)


## ---- ml-arima-fit ----
set.seed(13)
fit_arima <- auto.arima(beer_sales_ts)
fit_arima


## ---- ml-arima-coefficients ----
sw_tidy(fit_arima)


## ---- ml-arima-statistics ----
sw_glance(fit_arima) |>
  glimpse()


## ---- ml-arima-fitted-values ----
sw_augment(fit_arima, timetk_idx = TRUE)


## ---- arima-diagnostics ----
ml_plots[["arima-diagnostics"]] <- {
sw_augment(fit_arima, timetk_idx = TRUE) |>
  ggplot(aes(x = index, y = .resid)) +
  geom_hline(yintercept = 0, color = "red", linewidth = 1) +
  geom_point(size = 4, alpha = 0.5) +
  labs(x = "Date", y = "Residuals (USD millions)") +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y") +
  theme_tq() +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
ml_plots[["arima-diagnostics"]]


## ---- ml-arima-forecast ----
fcast_arima <- forecast(fit_arima, h = 12)
fcast_arima


## ---- ml-arima-forecast-tibble ----
fcast_tbl <- sw_sweep(fcast_arima, timetk_idx = TRUE)
tail(fcast_tbl, 12)


## ---- ml-arima-test-errors ----
actuals_tbl <- select(test_tbl, date, sales)
arima_points <- fcast_tbl |>
  filter(key == "forecast") |>
  transmute(model = "forecast ARIMA", date = index, pred = sales)
arima_aligned <- aligned_forecasts(arima_points, actuals_tbl$date)
error_tbl_arima <- forecast_error_tbl("forecast ARIMA", test_tbl, arima_aligned[, 1])
error_tbl_arima


## ---- ml-arima-test-metrics ----
metric_tbl(error_tbl_arima$actual, error_tbl_arima$pred) |>
  glimpse()


## ---- arima-sales ----
ml_plots[["arima-sales"]] <- {
fcast_tbl |>
  filter(index >= windows$validation[1]) |>
  ggplot(aes(x = index, y = sales, color = key, shape = key)) +
  geom_ribbon(aes(ymin = lo.95, ymax = hi.95),
              fill = "#D5DBFF", color = NA, linewidth = 0) +
  geom_ribbon(aes(ymin = lo.80, ymax = hi.80),
              fill = "#596DD5", color = NA, linewidth = 0, alpha = 0.8) +
  geom_line(data = function(x) filter(x, key == "actual"), linewidth = 0.5) +
  geom_line(data = function(x) filter(x, key == "forecast"), linewidth = 0.85, alpha = 0.68) +
  geom_point(data = function(x) filter(x, key == "actual"), size = 1.8) +
  geom_point(data = function(x) filter(x, key == "forecast"), size = 1.8, alpha = 0.68) +
  geom_line(aes(x = date, y = sales), color = "black",
            data = actuals_tbl, linewidth = 0.5, inherit.aes = FALSE) +
  geom_point(aes(x = date, y = sales), color = "black", shape = 16,
             size = 1.8, data = actuals_tbl, inherit.aes = FALSE) +
  geom_vline(xintercept = as.numeric(max(windows$pretest)), linetype = 2) +
  labs(x = "Date", y = "Sales (USD millions)", color = NULL, shape = NULL,
       caption = sprintf("MAPE \u2248 %.2f%%", 100 * mean(abs(error_tbl_arima$error_pct)))) +
  scale_x_date(date_breaks = "6 months", date_labels = "%b %Y") +
  scale_color_manual(values = c("actual" = "black", "forecast" = "red"),
                     breaks = c("actual", "forecast"),
                     labels = c("Observed", "ARIMA forecast")) +
  scale_shape_manual(values = c("actual" = 16, "forecast" = 16),
                     breaks = c("actual", "forecast"),
                     labels = c("Observed", "ARIMA forecast")) +
  judgment_figure_theme() +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
ml_plots[["arima-sales"]]


## ---- ml-average-forecast ----
test_classical <- fpp3_predictions(train_valid_tbl, test_tbl$date)
test_supervised <- aligned_forecasts(ml_errors, test_tbl$date)
test_predictions <- cbind(test_classical, test_supervised, arima_aligned)[, eligible_methods, drop = FALSE]
test_combined <- apply_blends(test_predictions, frozen_rules)
test_blend_scores <- score_forecasts(test_combined, test_tbl$sales)
test_individual <- score_forecasts(test_predictions, test_tbl$sales)
average <- tibble(date = yearmonth(test_tbl$date), sales = test_tbl$sales,
                  av_fc = test_combined[, selected_rule]) |>
  mutate(error = sales - av_fc, error_pct = error / sales)
average


## ---- equal-weight-forecast ----
ml_plots[["equal-weight-forecast"]] <- {
beer |>
  filter(date >= windows$validation[1]) |>
  ggplot(aes(x = yearmonth(date), y = sales)) +
  geom_line(aes(color = "Observed"), linewidth = 0.5) +
  geom_point(aes(color = "Observed", shape = "Observed"), size = 1.7) +
  geom_line(aes(y = av_fc, color = "Selected average"), linewidth = 0.85, alpha = 0.68,
            data = average) +
  geom_point(aes(y = av_fc, color = "Selected average", shape = "Selected average"),
             size = 2, alpha = 0.68, data = average) +
  geom_vline(xintercept = as.numeric(max(windows$pretest)), linetype = 2) +
  scale_color_manual(values = c("Observed" = "black", "Selected average" = "red"),
                     breaks = c("Observed", "Selected average")) +
  scale_shape_manual(values = c("Observed" = 16, "Selected average" = 16),
                     breaks = c("Observed", "Selected average")) +
  labs(x = "Date", y = "Sales (USD millions)", color = NULL, shape = NULL,
       caption = sprintf("MAPE \u2248 %.2f%%", 100 * mean(abs(average$error_pct)))) +
  judgment_figure_theme() +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
ml_plots[["equal-weight-forecast"]]


## ---- ml-final-comparison ----
last <- tail(train_valid_tbl$sales, 1)
basic_predictions <- cbind(Mean = rep(mean(train_valid_tbl$sales), 12),
  Naive = rep(last, 12),
  Drift = last + seq_len(12) * (last - train_valid_tbl$sales[1]) / (nrow(train_valid_tbl) - 1))
test_benchmarks <- score_forecasts(basic_predictions, test_tbl$sales)
test_scores <- bind_rows(test_individual, test_benchmarks, test_blend_scores) |>
  arrange(rmse)


## ---- ml-budget-errors ----
# Attribute the full test loss, keeping every date and the original membership.
budget_errors <- tibble(
  date = test_tbl$date,
  members_above = rowSums(test_predictions[, frozen_members, drop = FALSE] > test_tbl$sales),
  all_above = members_above == length(frozen_members),
  combined_error = average$error,
  seasonal_error = test_tbl$sales - test_predictions[, "Seasonal naive"],
  share_squared_error = combined_error^2 / sum(combined_error^2)
)
stopifnot(identical(budget_errors$date, as.Date(average$date)),
          isTRUE(all.equal(sum(budget_errors$share_squared_error), 1)))

## ---- ml-reference-summary ----
arima_coefficients <- sw_tidy(fit_arima)
arima_statistics <- sw_glance(fit_arima)
arima_augmented <- sw_augment(fit_arima, timetk_idx = TRUE)
lm_coefficients <- coef(fit_lm_final)
tree_structure <- list(frame = fit_tree_final$frame, splits = fit_tree_final$splits)
nnet_parameters <- lapply(fit_nnet_final, function(fit) {
  list(weights = fit$fit$wts, columns = fit$columns, center = fit$center,
       scale = fit$scale, y_center = fit$y_center, y_scale = fit$y_scale)
})
objects <- c("beer", "windows", "beer_clean", "train_tbl", "valid_tbl", "test_tbl",
  "train_valid_tbl", "tree_validation", "best_cp", "nnet_seeds", "nnet_validation",
  "best_nnet", "nnet_test_runs", "ml_errors", "ml_summary", "eligible_methods",
  "valid_predictions", "validation_individual", "validation_blend_scores",
  "historical_origins", "historical_predictions", "historical",
  "frozen_rules", "selected_rule", "blend_steps", "test_predictions", "test_scores",
  "test_blend_scores", "average", "arima_coefficients", "arima_statistics",
  "arima_augmented", "lm_coefficients", "tree_structure", "nnet_parameters",
  "pair_errors", "sign_comparison", "next_block_scores", "budget_errors")
