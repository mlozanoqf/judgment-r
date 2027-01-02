## ---- fpp3-get-data ----
beer <- read_forecast_sales(fpp3_chapter_dir)
windows <- forecast_windows(beer$date)

## ---- fpp3-first-observations ----
head(beer)

## ---- fpp3-rename-sales ----
beer <- beer |>
  rename(sales = price)

tail(beer)

## ---- wholesale-sales ----
fpp3_plots[["wholesale-sales"]] <- {
beer |>
  ggplot(aes(date, sales)) +
  annotate("rect", xmin = windows$test[1],
           xmax = max(windows$test) + months(1), ymin = -Inf, ymax = Inf,
           alpha = 0.25, fill = "pink") +
  annotate("text", x = windows$pretest[31], y = 15000,
           label = "Train region", size = 3.5) +
  annotate("text", x = windows$test[7], y = 9000,
           label = "Test\nregion", size = 3.5) +
  geom_line(color = "black", linewidth = 0.5) +
  geom_point(color = "black", alpha = 0.7, size = 1.7) +
  judgment_figure_theme() +
  scale_x_date(breaks = seq(as.Date("2014-01-01"), as.Date("2026-01-01"), by = "2 years"),
               date_labels = "%Y") +
  labs(subtitle = paste("Train", forecast_window_label(windows$pretest),
                         "| Test", forecast_window_label(windows$test)),
       x = "Date", y = "Sales (USD millions)",
       caption = "The test region is hidden from the models during fitting;\nit is shown here to evaluate the twelve forecasts made before the test.") +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["wholesale-sales"]]

## ---- wholesale-sales-zoom ----
fpp3_plots[["wholesale-sales-zoom"]] <- {
beer |>
  filter(date >= windows$pretest[121]) |>
  ggplot(aes(date, sales)) +
  annotate("rect", xmin = windows$test[1],
           xmax = max(windows$test) + months(1), ymin = -Inf, ymax = Inf,
           alpha = 0.25, fill = "pink") +
  annotate("text", x = windows$pretest[128], y = 8000,
           label = "Train region", size = 3.5) +
  annotate("text", x = windows$test[7], y = 8000,
           label = "Test region", size = 3.5) +
  geom_line(color = "black", linewidth = 0.5) +
  geom_point(color = "black", alpha = 0.7, size = 1.7) +
  judgment_figure_theme() +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y") +
  labs(subtitle = paste("Train", forecast_window_label(windows$pretest),
                         "| Test", forecast_window_label(windows$test)),
       x = "Date", y = "Sales (USD millions)",
       caption = "The test region is hidden from the models during fitting;\nit is shown here to evaluate the twelve forecasts made before the test.") +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["wholesale-sales-zoom"]]

## ---- fpp3-monthly-index ----
beer_tbls <- beer
beer_tbls$date <- yearmonth(beer_tbls$date)
beer_tbls <- as_tsibble(beer_tbls)

## ---- sales-x11-decomposition ----
x11_components <- beer_tbls |>
  model(x11 = X_13ARIMA_SEATS(sales ~ x11())) |>
  components()
fpp3_plots[["sales-x11-decomposition"]] <- autoplot(x11_components) +
  labs(y = NULL, x = "Date")
fpp3_plots[["sales-x11-decomposition"]]

## ---- fpp3-x11-reconstruction ----
x11_tolerance <- 1e-8
x11_reconstruction <- x11_components |>
  as_tibble() |>
  select(date, sales, trend, seasonal, irregular) |>
  slice_tail(n = 5) |>
  mutate(reconstructed = trend * seasonal * irregular,
         difference = sales - reconstructed)
stopifnot(nrow(x11_reconstruction) == 5L,
          max(abs(x11_reconstruction$difference)) < x11_tolerance)

## ---- fpp3-trend-inspection ----
x11_trend_rows <- x11_components |>
  select(date, sales, trend) |>
  filter_index("2020-03" ~ "2020-10")
x11_june <- filter(x11_trend_rows, date == yearmonth("2020 Jun"))$trend
x11_july <- filter(x11_trend_rows, date == yearmonth("2020 Jul"))$trend
x11_latest <- slice_tail(as_tibble(x11_components), n = 1)
x11_peak <- x11_components |>
  as_tibble() |>
  filter(date >= yearmonth("2020 Jul")) |>
  slice_max(trend, n = 1, with_ties = FALSE)
x11_level_change <- x11_latest$trend - x11_july
x11_level_pct <- 100 * x11_level_change / x11_july

## ---- sales-trend ----
fpp3_plots[["sales-trend"]] <- {
x11_components |>
  select(date, trend) |>
  ggplot(aes(yearmonth(date), trend)) + 
  geom_point(alpha = 0.3, size = 4) +
  geom_point(data = function(data) dplyr::filter(data, date == yearmonth("2020-06")), 
             alpha = 0.3, size = 4, colour = "red") +
  geom_point(data = function(data) dplyr::filter(data, date == yearmonth("2020-07")), 
             alpha = 0.3, size = 4, colour = "red") +
  labs(y = "Trend (USD millions)", x = "Date") +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["sales-trend"]]

## ---- fpp3-irregular-inspection ----
x11_irregular <- x11_components |>
  select(date, sales, irregular) |>
  filter(irregular < 0.95) |>
  head(3)

## ---- irregular-spikes ----
fpp3_plots[["irregular-spikes"]] <- {
x11_components |>
  select(date, irregular) |>
  ggplot(aes(yearmonth(date), irregular)) + 
  geom_point(alpha = 0.3, size = 4) +
  geom_point(data = function(data) dplyr::filter(data, date == yearmonth("2020-04")), 
             alpha = 0.3, size = 4, colour = "red") +
  geom_point(data = function(data) dplyr::filter(data, date == yearmonth("2020-12")), 
             alpha = 0.3, size = 4, colour = "red") +
  labs(y = "Irregular (ratio)", x = "Date") +
  scale_y_continuous(labels = scales::label_number())
}
fpp3_plots[["irregular-spikes"]]

## ---- sales-seats-decomposition ----
fpp3_plots[["sales-seats-decomposition"]] <- {
beer_tbls |>
  model(seats = X_13ARIMA_SEATS(sales ~ seats())) |>
  components() |>
  autoplot() +
  labs(y = NULL, x = "Date")
}
fpp3_plots[["sales-seats-decomposition"]]

## ---- seasonal-sales ----
fpp3_plots[["seasonal-sales"]] <- {
beer_tbls |>
  gg_season(sales, labels = "none", max_col_discrete = 14, linewidth = 0.6) +
  guides(colour = guide_legend(nrow = 2)) +
  labs(y = "Sales (USD millions)", x = "Month") +
  judgment_figure_theme() +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["seasonal-sales"]]

## ---- recent-seasonal-sales ----
fpp3_plots[["recent-seasonal-sales"]] <- {
beer_tbls |>
  filter(year(date) >= max(year(date)) - 3L) |>
  gg_season(sales, labels = "none", linewidth = 0.6) +
  geom_point(size = 1.3) +
  guides(colour = guide_legend(nrow = 1)) +
  labs(y = "Sales (USD millions)", x = "Month", colour = "Year") +
  judgment_figure_theme() +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["recent-seasonal-sales"]]

## ---- monthly-subseries ----
fpp3_plots[["monthly-subseries"]] <- {
beer_tbls |>
  gg_subseries(sales) +
  labs(y = "Sales (USD millions)", x = "Date") +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["monthly-subseries"]]

## ---- sales-autocorrelation ----
fpp3_plots[["sales-autocorrelation"]] <- {
beer_tbls |>
  ACF(sales, lag_max = 60) |>
  autoplot()
}
fpp3_plots[["sales-autocorrelation"]]

## ---- fpp3-sample-split ----
beer_train <- beer_tbls |>
  filter(as.Date(date) %in% windows$pretest) |>
  select(date, sales)
beer_test <- beer_tbls |>
  filter(as.Date(date) %in% windows$test) |>
  select(date, sales)
stopifnot(nrow(beer_train) == 144L, nrow(beer_test) == 12L,
          identical(as.Date(beer_train$date), windows$pretest),
          identical(as.Date(beer_test$date), windows$test))
stopifnot(identical(as.Date(beer_test$date),
                    seq(max(as.Date(beer_train$date)), by = "month",
                        length.out = 13L)[-1L]))

## ---- fpp3-simple-fit ----
beer_fit <- beer_train |>
  model("fpp3: mean" = MEAN(sales), "fpp3: naïve" = NAIVE(sales),
    "fpp3: seasonal naïve" = SNAIVE(sales), 
    "fpp3: drift" = RW(sales ~ drift()))
glance(beer_fit)

## ---- fpp3-simple-forecast ----
beer_fc <- beer_fit |>
  fabletools::forecast(h = 12)
forecast_months <- split(as.Date(beer_fc$date), beer_fc$.model)
stopifnot(all(vapply(forecast_months, identical, logical(1),
                     as.Date(beer_test$date))))
seasonal_naive <- beer_fc[beer_fc$.model == "fpp3: seasonal naïve", ]
stopifnot(isTRUE(all.equal(seasonal_naive$.mean, tail(beer_train$sales, 12L))))

## ---- fpp3-simple-accuracy ----
mape_table <- fabletools::accuracy(beer_fc, beer_test) |>
  select(.model, MAPE) |>
  arrange(desc(-MAPE))
mape_table

## ---- fpp3-seasonal-naive-accuracy ----
sn_mape <- fabletools::accuracy(beer_fc, beer_test) |>
  filter(.model == "fpp3: seasonal naïve") |>
  select(MAPE) |>
  unlist()
sn_mape

## ---- four-simple-forecasts ----
fpp3_plots[["four-simple-forecasts"]] <- {
beer_fc |>
  autoplot(beer_tbls, level = NULL) +
  geom_vline(xintercept = windows$test[1], lty = 2) +
  labs(y = "Sales (USD millions)", x = "Date") +
  guides(colour = guide_legend(title = "Forecast:")) +
  theme(legend.position = "bottom") +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["four-simple-forecasts"]]

## ---- four-simple-forecasts-zoom ----
fpp3_plots[["four-simple-forecasts-zoom"]] <- {
beer_zoom <- beer_tbls |>
  select(date, sales) |>
  filter(as.Date(date) >= windows$pretest[121])

beer_fc |>
  autoplot(beer_zoom, level = NULL, lwd = 2)  +
  geom_vline(xintercept = windows$test[1], lty = 2) +
  labs(y = "Sales (USD millions)", x = "Date") +
  guides(colour = guide_legend(title = "Forecast:")) +
  theme(legend.position = "bottom")
}
fpp3_plots[["four-simple-forecasts-zoom"]]

## ---- seasonal-naive-zoom ----
fpp3_plots[["seasonal-naive-zoom"]] <- {
beer_zoom <- beer_tbls |>
  select(date, sales) |>
  filter(as.Date(date) >= windows$pretest[121])

beer_sn_fc <- beer_fc |>
  filter(.model == "fpp3: seasonal naïve")

ggplot(beer_zoom, aes(yearmonth(date), sales)) +
  geom_line(aes(color = "Observed"), linewidth = 0.5) +
  geom_point(aes(color = "Observed", shape = "Observed"), size = 1.7) +
  geom_line(aes(y = .mean, color = "Seasonal-naive forecast"), linewidth = 0.85, alpha = 0.68,
            data = beer_sn_fc) +
  geom_point(aes(y = .mean, color = "Seasonal-naive forecast", shape = "Seasonal-naive forecast"),
             size = 2, alpha = 0.68, data = beer_sn_fc) +
  geom_vline(xintercept = max(windows$pretest), linetype = 2) +
  scale_color_manual(values = c("Observed" = "black", "Seasonal-naive forecast" = "red"),
                     breaks = c("Observed", "Seasonal-naive forecast")) +
  scale_shape_manual(values = c("Observed" = 16, "Seasonal-naive forecast" = 16),
                     breaks = c("Observed", "Seasonal-naive forecast")) +
  labs(x = "Date", y = "Sales (USD millions)", color = NULL, shape = NULL,
       caption = sprintf("MAPE \u2248 %.2f%%", sn_mape)) +
  judgment_figure_theme() +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["seasonal-naive-zoom"]]

## ---- fpp3-ets-fit ----
beer_ets <- beer_train |>
  model(ETS(sales))
report(beer_ets)

## ---- ets-state-components ----
fpp3_plots[["ets-state-components"]] <- {
components(beer_ets) |>
  autoplot() +
  labs(x = "Date", y = NULL)
}
fpp3_plots[["ets-state-components"]]

## ---- fpp3-ets-forecast ----
beer_ets_fc <- beer_ets |>
  fabletools::forecast(h = 12)
beer_ets_fc

## ---- fpp3-ets-reconstruction ----
ets_states <- as_tibble(components(beer_ets))
ets_parameters <- tidy(beer_ets)
loading <- setNames(ets_parameters$estimate, ets_parameters$term)
T <- nrow(ets_states)
before_T <- ets_states[T - 1L, ]
at_T <- ets_states[T, ]
old_season <- ets_states$season[T - 12L]
prelevel <- before_T$level + before_T$slope
one_step <- prelevel * old_season
relative_error <- at_T$sales / one_step - 1
updated <- c(level = prelevel * (1 + loading[["alpha"]] * relative_error),
  slope = before_T$slope + loading[["beta"]] * prelevel * relative_error,
  season = old_season * (1 + loading[["gamma"]] * relative_error))

horizon <- seq_len(12)
seasonal_states <- ets_states[T + horizon - 12L, ]
projected_level <- at_T$level + horizon * at_T$slope
ets_manual <- tibble(month = beer_ets_fc$date, horizon, projected_level,
                     state_month = seasonal_states$date, factor = seasonal_states$season,
                     forecast = projected_level * seasonal_states$season)
ets_max_difference <- max(abs(ets_manual$forecast - beer_ets_fc$.mean))
stopifnot(max(abs(updated - unlist(at_T[c("level", "slope", "season")]))) < 1e-8,
          abs(relative_error - at_T$remainder) < 1e-10,
          identical(as.Date(ets_manual$month), windows$test), ets_max_difference < 1e-8)

## ---- fpp3-ets-intervals ----
ets_intervals <- beer_ets_fc |>
  as_tibble() |>
  transmute(month = date, horizon = row_number(), mean = .mean,
            variance = distributional::variance(sales), sd = sqrt(variance),
            relative_sd_pct = 100 * sd / mean,
            lower_rounded_z = mean - 1.96 * sd, upper_rounded_z = mean + 1.96 * sd,
            lower = mean - qnorm(0.975) * sd, upper = mean + qnorm(0.975) * sd)
stopifnot(max(abs(ets_intervals$lower - quantile(beer_ets_fc$sales, 0.025)),
              abs(ets_intervals$upper - quantile(beer_ets_fc$sales, 0.975))) < 1e-8)
stopifnot(identical(ets_intervals$month, beer_test$date))
ets_test_bands <- ets_intervals |>
  transmute(month, forecast = mean, lower, upper, observed = beer_test$sales,
            inside = observed >= lower & observed <= upper,
            absolute_error = abs(observed - forecast))

## ---- fpp3-ets-accuracy ----
ets_mape <- fabletools::accuracy(beer_ets_fc, beer_test) |>
  select(MAPE) |>
  unlist()
ets_mape

## ---- ets-forecast ----
fpp3_plots[["ets-forecast"]] <- {
  autoplot(beer_ets_fc, beer_tbls, level = c(80, 95)) +
  geom_vline(xintercept = windows$test[1], lty = 2) +
  labs(x = "Date", y = "Sales (USD millions)") +
  theme(legend.position = "bottom") +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["ets-forecast"]]

## ---- ets-forecast-zoom ----
fpp3_plots[["ets-forecast-zoom"]] <- {
ggplot(beer_zoom, aes(yearmonth(date), sales)) +
  geom_line(aes(color = "Observed"), linewidth = 0.5) +
  geom_point(aes(color = "Observed", shape = "Observed"), size = 1.7) +
  geom_line(aes(y = .mean, color = "ETS forecast"), linewidth = 0.85, alpha = 0.68,
            data = beer_ets_fc) +
  geom_point(aes(y = .mean, color = "ETS forecast", shape = "ETS forecast"),
             size = 2, alpha = 0.68, data = beer_ets_fc) +
  geom_vline(xintercept = max(windows$pretest), linetype = 2) +
  scale_color_manual(values = c("Observed" = "black", "ETS forecast" = "red"),
                     breaks = c("Observed", "ETS forecast")) +
  scale_shape_manual(values = c("Observed" = 16, "ETS forecast" = 16),
                     breaks = c("Observed", "ETS forecast")) +
  labs(x = "Date", y = "Sales (USD millions)", color = NULL, shape = NULL,
       caption = sprintf("MAPE \u2248 %.2f%%", ets_mape)) +
  judgment_figure_theme() +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["ets-forecast-zoom"]]

## ---- fpp3-ets-comparison ----
mape_updated <- mape_table |>
  add_row(.model = paste("fpp3:", format(beer_ets[[1]][[1]])), MAPE = ets_mape) |>
  arrange(desc(-MAPE))
mape_updated

## ---- fig-fpp3-conditional-horizons ----
conditional_horizons <- local({
  h <- 1:10
  mu <- 100
  sigma <- 4
  theta <- 0.8
  phi <- 0.8
  last_shock <- 10
  last_value <- 110

  conditional_mean <- c(mu + ifelse(h == 1L, theta * last_shock, 0),
                        mu + phi^h * (last_value - mu))
  conditional_variance <- sigma^2 * c(1 + (h > 1L) * theta^2,
                                     (1 - phi^(2 * h)) / (1 - phi^2))
  half_width <- qnorm(0.975) * sqrt(conditional_variance)
  data.frame(horizon = rep(h, 2), process = factor(rep(c("MA(1)", "AR(1)"), each = length(h)),
                              levels = c("MA(1)", "AR(1)")),
             conditional_mean, conditional_variance, long_run_mean = mu,
             lower = conditional_mean - half_width, upper = conditional_mean + half_width)
})

fpp3_plots[["fig-fpp3-conditional-horizons"]] <-
  ggplot(conditional_horizons, aes(horizon, conditional_mean)) +
  geom_ribbon(aes(ymin = lower, ymax = upper), fill = "#2266AA", alpha = 0.18) +
  geom_hline(aes(yintercept = long_run_mean), colour = "grey45", linetype = "dashed") +
  geom_line(colour = "#2266AA", linewidth = 0.8) +
  geom_point(colour = "#2266AA", size = 1.6) +
  facet_wrap(vars(process), ncol = 1, dir = "v") +
  scale_x_continuous(breaks = 1:10) +
  labs(x = "Horizon (periods after T)", y = "Series value (illustrative units)",
       caption = "Dashed line: long-run mean. Shading: pointwise 95% prediction interval.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"),
        plot.caption = element_text(hjust = 0))
fpp3_plots[["fig-fpp3-conditional-horizons"]]

## ---- fpp3-arima-identification ----
arima_identification <- beer_train |>
  mutate(annual_change = difference(sales, lag = 12),
         stationary_candidate = difference(annual_change))
training_acf <- ACF(arima_identification, sales, lag_max = 36)
annual_change_acf <- ACF(arima_identification, annual_change, lag_max = 36)
seasonal_diffs <- features(arima_identification, sales, unitroot_nsdiffs)$nsdiffs
ordinary_diffs <- features(arima_identification, annual_change, unitroot_ndiffs)$ndiffs
arima_correlograms <- bind_rows(
  ACF(arima_identification, stationary_candidate, lag_max = 36) |>
    as_tibble() |> transmute(lag = vctrs::vec_data(lag), value = acf, panel = "ACF"),
  PACF(arima_identification, stationary_candidate, lag_max = 36) |>
    as_tibble() |> transmute(lag = vctrs::vec_data(lag), value = pacf, panel = "PACF"))
guide <- qnorm(0.975) / sqrt(sum(!is.na(arima_identification$stationary_candidate)))

## ---- fig-fpp3-arima-identification ----
fpp3_plots[["fig-fpp3-arima-identification"]] <-
  ggplot(arima_correlograms, aes(lag, value)) +
  geom_hline(yintercept = 0, colour = "gray45", linewidth = 0.35) +
  geom_hline(yintercept = c(-guide, guide), linetype = 2, colour = "gray45") +
  geom_segment(aes(xend = lag, yend = 0), colour = "#30587A", linewidth = 0.65) +
  facet_wrap(vars(panel), ncol = 1) +
  scale_x_continuous(breaks = c(1, 6, 12, 18, 24, 30, 36)) +
  labs(x = "Lag (months)", y = "Correlation") +
  judgment_figure_theme()
fpp3_plots[["fig-fpp3-arima-identification"]]

## ---- fpp3-arima-manual ----
arima_manual <- beer_train |>
  model(ar2 = ARIMA(sales ~ 0 + pdq(2, 1, 0) + PDQ(0, 1, 0)),
        ma4 = ARIMA(sales ~ 0 + pdq(0, 1, 4) + PDQ(0, 1, 0)),
        ma4_sma1 = ARIMA(sales ~ 0 + pdq(0, 1, 4) + PDQ(0, 1, 1)))

## ---- fpp3-arima-fit ----
beer_arima <- beer_train |>
  model(arima_auto = ARIMA(sales, stepwise = FALSE, approx = FALSE))
report(beer_arima)

## ---- fpp3-arima-candidate-diagnostics ----
candidate_innovations <- bind_rows(as_tibble(augment(arima_manual)),
                                   as_tibble(augment(beer_arima))) |>
  filter(date >= yearmonth(windows$pretest[14])) |>
  as_tsibble(index = date, key = .model)
stopifnot(identical(sort(unique(as.Date(candidate_innovations$date))), windows$pretest[-seq_len(13)]),
          all(is.finite(candidate_innovations$.innov)))
candidate_acf <- candidate_innovations |>
  ACF(.innov, lag_max = 24) |>
  as_tibble() |>
  mutate(lag = vctrs::vec_data(lag)) |>
  summarise(acf_1 = acf[lag == 1L], acf_12 = acf[lag == 12L],
            peak_acf = acf[which.max(abs(acf))], peak_lag = lag[which.max(abs(acf))],
            .by = .model)
arima_candidate_diagnostics <- bind_rows(glance(arima_manual), glance(beer_arima)) |>
  select(.model, AICc) |>
  left_join(candidate_acf, by = ".model")

## ---- arima-residuals ----
fpp3_plots[["arima-residuals"]] <- {
residual_display <- beer_arima |>
  select(arima_auto) |>
  gg_tsresiduals()
residual_display[[1]] <- residual_display[[1]] +
  labs(x = "Date", y = "Innovation residual (USD millions)") +
  judgment_figure_theme()
# Keep the native lag scale and all diagnostic data; shorten only its labels.
lag_scale <- residual_display[[2]]$scales$get_scales("x")$clone()
lag_scale$labels <- function(x) {
  labels <- sub(" months?$", "", as.character(x))
  labels <- sub("\\.0$", "", labels)
  labels[is.na(x)] <- NA_character_
  labels
}
residual_display[[2]] <- residual_display[[2]] + lag_scale +
  labs(x = "Lag (months)", y = "ACF") + judgment_figure_theme()
residual_display[[3]] <- residual_display[[3]] +
  labs(x = "Residual (USD millions)", y = "Count") + judgment_figure_theme()
residual_display
}
fpp3_plots[["arima-residuals"]]

## ---- fpp3-arima-forecast ----
beer_arima_fc <- beer_arima |>
  fabletools::forecast(h = 12)
beer_arima_fc

## ---- fpp3-arima-accuracy ----
arima_mape <- fabletools::accuracy(beer_arima_fc, beer_test) |>
  select(MAPE) |>
  unlist()
arima_mape

## ---- arima-forecast ----
fpp3_plots[["arima-forecast"]] <- {
beer_arima_fc |>
  autoplot(beer_tbls, level = NULL) +
  geom_vline(xintercept = windows$test[1], lty = 2) +
  labs(y = "Sales (USD millions)", x = "Date") +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["arima-forecast"]]

## ---- arima-forecast-zoom ----
fpp3_plots[["arima-forecast-zoom"]] <- {
ggplot(beer_zoom, aes(yearmonth(date), sales)) +
  geom_line(aes(color = "Observed"), linewidth = 0.5) +
  geom_point(aes(color = "Observed", shape = "Observed"), size = 1.7) +
  geom_line(aes(y = .mean, color = "ARIMA forecast"), linewidth = 0.85, alpha = 0.68,
            data = beer_arima_fc) +
  geom_point(aes(y = .mean, color = "ARIMA forecast", shape = "ARIMA forecast"),
             size = 2, alpha = 0.68, data = beer_arima_fc) +
  geom_vline(xintercept = max(windows$pretest), linetype = 2) +
  scale_color_manual(values = c("Observed" = "black", "ARIMA forecast" = "red"),
                     breaks = c("Observed", "ARIMA forecast")) +
  scale_shape_manual(values = c("Observed" = 16, "ARIMA forecast" = 16),
                     breaks = c("Observed", "ARIMA forecast")) +
  labs(x = "Date", y = "Sales (USD millions)", color = NULL, shape = NULL,
       caption = sprintf("MAPE \u2248 %.2f%%", arima_mape)) +
  judgment_figure_theme() +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["arima-forecast-zoom"]]

## ---- fpp3-arima-comparison ----
mape_updated <- mape_updated |>
  add_row(.model = paste("fpp3:", format(beer_arima[[1]][[1]])), MAPE = arima_mape) |>
  arrange(desc(-MAPE))
mape_updated

## ---- fpp3-nnar-fit ----
# Replay the state recorded before the first reference NNAR fit.
restore_nnar_state(fpp3_chapter_dir)
beer_nnet <- beer_train |>
  model(NNETAR(sales))
report(beer_nnet)

## ---- fig-fpp3-nnar-architecture ----
inputs <- tibble(lag = c(1:10, 12), y = 11:1,
                 label = c(paste("Lag", 1:10), "Lag 12 (seasonal)"))
hidden <- tibble(unit = seq_len(6), y = seq(9.75, 2.25, length.out = 6))
input_edges <- crossing(input = inputs$y, hidden = hidden$y)
fpp3_plots[["fig-fpp3-nnar-architecture"]] <- ggplot() +
  geom_segment(data = input_edges, aes(x = 1, y = input, xend = 2, yend = hidden),
               colour = "#557389", alpha = 0.26, linewidth = 0.3) +
  geom_segment(data = hidden, aes(x = 2, y = y, xend = 3, yend = 6),
               colour = "#39596B", linewidth = 0.48) +
  geom_point(data = filter(inputs, lag != 12), aes(x = 1, y = y),
             size = 2.7, colour = "#30587A") +
  geom_point(data = filter(inputs, lag == 12), aes(x = 1, y = y),
             shape = 23, size = 3.5, fill = "#D79435", colour = "#422B11") +
  geom_text(data = inputs, aes(x = 0.93, y = y, label = label), hjust = 1, size = 3.3) +
  geom_point(data = hidden, aes(x = 2, y = y), size = 5.4, colour = "#30587A") +
  geom_text(data = hidden, aes(x = 2, y = y, label = unit), colour = "white", size = 2.9) +
  annotate("point", x = 3, y = 6, size = 4.5, colour = "#30587A") +
  annotate("text", x = 3.09, y = 6, label = "One-step\nprediction", hjust = 0, size = 3.3) +
  annotate("text", x = c(0.84, 2, 3.04), y = 12.15,
           label = c("11 sales inputs", "6 nonlinear units", "1 linear output"),
           fontface = "bold", size = 3.4) +
  coord_cartesian(xlim = c(0.05, 3.88), ylim = c(0.55, 12.55), expand = FALSE) +
  theme_void()
fpp3_plots[["fig-fpp3-nnar-architecture"]]

## ---- fpp3-nnar-forecast ----
beer_nnet_fc <- beer_nnet |>
  fabletools::forecast(h = 12)
beer_nnet_fc

## ---- fpp3-nnar-accuracy ----
nnet_mape <- fabletools::accuracy(beer_nnet_fc, beer_test) |>
  select(MAPE) |>
  unlist()
nnet_mape

## ---- fpp3-nnar-intervals ----
# Each quantile uses the simulated sales for one horizon, before scoring.
stopifnot(identical(beer_nnet_fc$date, beer_test$date))
nnar_test_bands <- beer_nnet_fc |>
  as_tibble() |>
  transmute(month = date, forecast = .mean,
            lower = quantile(sales, 0.025), upper = quantile(sales, 0.975),
            observed = beer_test$sales, inside = observed >= lower & observed <= upper,
            absolute_error = abs(observed - forecast))
stopifnot(all(is.finite(nnar_test_bands$lower)), all(is.finite(nnar_test_bands$upper)),
          all(nnar_test_bands$lower <= nnar_test_bands$upper))

## ---- neural-network-forecast ----
fpp3_plots[["neural-network-forecast"]] <- {
beer_nnet_fc |>
  autoplot(beer_tbls, level = NULL) +
  geom_vline(xintercept = windows$test[1], lty = 2) +
  labs(y = "Sales (USD millions)", x = "Date") +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["neural-network-forecast"]]

## ---- neural-network-forecast-zoom ----
fpp3_plots[["neural-network-forecast-zoom"]] <- {
ggplot(beer_zoom, aes(yearmonth(date), sales)) +
  geom_line(aes(color = "Observed"), linewidth = 0.5) +
  geom_point(aes(color = "Observed", shape = "Observed"), size = 1.7) +
  geom_line(aes(y = .mean, color = "NNAR forecast"), linewidth = 0.85, alpha = 0.68,
            data = beer_nnet_fc) +
  geom_point(aes(y = .mean, color = "NNAR forecast", shape = "NNAR forecast"),
             size = 2, alpha = 0.68, data = beer_nnet_fc) +
  geom_vline(xintercept = max(windows$pretest), linetype = 2) +
  scale_color_manual(values = c("Observed" = "black", "NNAR forecast" = "red"),
                     breaks = c("Observed", "NNAR forecast")) +
  scale_shape_manual(values = c("Observed" = 16, "NNAR forecast" = 16),
                     breaks = c("Observed", "NNAR forecast")) +
  labs(x = "Date", y = "Sales (USD millions)", color = NULL, shape = NULL,
       caption = sprintf("MAPE \u2248 %.2f%%", nnet_mape)) +
  judgment_figure_theme() +
  scale_y_continuous(labels = scales::label_number(big.mark = ",", decimal.mark = "."))
}
fpp3_plots[["neural-network-forecast-zoom"]]

## ---- fpp3-final-comparison ----
mape_updated <- mape_updated |>
  add_row(.model = paste("fpp3:", format(beer_nnet[[1]][[1]])), MAPE = nnet_mape) |>
  arrange(desc(-MAPE))
mape_updated

## ---- fpp3-export-comparison ----
# run.R exports this comparison. Validation refits the models at each origin.
stopifnot(nrow(mape_updated) == 7L)

## ---- fpp3-export-forecasts ----
fpp3_fc <- bind_rows(beer_sn_fc, beer_ets_fc, beer_arima_fc,
                     beer_nnet_fc)

## ---- fpp3-reference-summary ----
seats_components <- beer_tbls |> model(seats = X_13ARIMA_SEATS(sales ~ seats())) |> components()
model_details <- list(ets = capture.output(report(beer_ets)), arima = capture.output(report(beer_arima)), nnar = capture.output(report(beer_nnet)))
model_coefficients <- list(ets = tidy(beer_ets), arima = tidy(beer_arima), nnar = tidy(beer_nnet))
model_statistics <- list(ets = glance(beer_ets), arima = glance(beer_arima), nnar = glance(beer_nnet))

## ---- fpp3-arima-diagnostic-values ----
arima_augmented <- as_tibble(augment(beer_arima))
arima_innovations <- as_tsibble(select(arima_augmented, date, .innov), index = date)
arima_acf <- as_tibble(ACF(arima_innovations, .innov, lag_max = 24))
arima_peak <- arima_augmented |> slice_max(abs(.innov), n = 1, with_ties = FALSE)
