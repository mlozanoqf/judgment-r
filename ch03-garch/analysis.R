# Complete Chapter 3 calculations and figures. Run through run.R or source
# after setup.R from the companion root. These labels locate printed excerpts.

## ---- get-garch-data ----
sp500 <- readRDS(file.path(garch_data_dir, "training-prices.rds")) |>
  mutate(return = price / lag(price) - 1)

## ---- prepare-garch-returns ----
returns <- sp500 |>
  filter(!is.na(return)) |>
  select(date, return)

u <- returns$return

long_run_variance <- stats::var(u, na.rm = TRUE)

## ---- fig-garch-returns ----
garch_plots[["fig-garch-returns"]] <- returns |>
  ggplot(aes(date, return)) +
  geom_hline(yintercept = 0, color = "gray60", linewidth = 0.4) +
  geom_line(color = "black", linewidth = 0.5) +
  labs(x = "Date", y = expression("Daily Return " * u[t])) +
  scale_y_continuous(labels = scales::percent) +
  theme_minimal(base_size = 12)

garch_plots[["fig-garch-returns"]]

## ---- garch-recursion ----
garch_variance <- function(u, omega, alpha, beta) {
  n <- length(u)
  v <- rep(NA_real_, n)

  if (n >= 2) {
    v[2] <- u[1]^2
  }

  if (n >= 3) {
    for (t in 3:n) {
      v[t] <- omega + alpha * u[t - 1]^2 + beta * v[t - 1]
    }
  }

  v
}

## ---- garch-likelihood ----
gaussian_loglik <- function(u, v) {
  valid <- is.finite(u) & is.finite(v) & v > 0

  if (!any(valid)) {
    stop("No valid observations are available for the Gaussian likelihood.")
  }

  list(
    value = -0.5 * sum(
      log(2 * pi) + log(v[valid]) + (u[valid]^2) / v[valid]
    ),
    n = sum(valid),
    valid = valid
  )
}

nll_garch <- function(par, u) {
  omega <- par[1]
  alpha <- par[2]
  beta <- par[3]

  if (omega <= 0 || alpha < 0 || beta < 0 || (alpha + beta) >= 1) {
    return(1e12)
  }

  v <- garch_variance(u, omega, alpha, beta)
  valid <- !is.na(v) & v > 0

  if (!any(valid)) {
    return(1e12)
  }

  -sum(-log(v[valid]) - (u[valid]^2) / v[valid])
}

## ---- fit-full-garch ----
start <- c(omega = 4e-6, alpha = 0.2, beta = 0.7)

fit_full <- optim(
  par = start,
  fn = nll_garch,
  u = u,
  method = "L-BFGS-B",
  lower = c(1e-12, 0, 0),
  upper = c(Inf, 1 - 1e-6, 1 - 1e-6),
  control = list(
    parscale = c(1e-6, 0.1, 0.1),
    factr = 1e7,
    pgtol = 1e-10
  )
)

if (fit_full$convergence != 0) {
  stop("The scaled Full MLE optimization did not converge.")
}

theta_full <- fit_full$par

omega_full <- theta_full["omega"]

alpha_full <- theta_full["alpha"]

beta_full <- theta_full["beta"]

v_full <- garch_variance(u, omega_full, alpha_full, beta_full)

likelihood_full <- gaussian_loglik(u, v_full)

valid_full <- likelihood_full$valid

n_full <- likelihood_full$n

loglik_full <- likelihood_full$value

nll_full <- nll_garch(theta_full, u)

loglik_full_from_conversion <-
  -nll_full / 2 - n_full / 2 * log(2 * pi)

stopifnot(isTRUE(all.equal(
  loglik_full,
  loglik_full_from_conversion,
  tolerance = 1e-10
)))

k_full <- 3

aic_full <- -2 * loglik_full + 2 * k_full

bic_full <- -2 * loglik_full + log(n_full) * k_full

ab_full <- alpha_full + beta_full

half_life_full <- ifelse(ab_full < 1, log(0.5) / log(ab_full), NA_real_)

full_summary <- tibble(
  metric = c(
    "omega",
    "alpha",
    "beta",
    "alpha + beta",
    "half-life in trading days",
    "logLik",
    "n_obs",
    "AIC",
    "BIC"
  ),
  value = c(
    omega_full,
    alpha_full,
    beta_full,
    ab_full,
    half_life_full,
    loglik_full,
    n_full,
    aic_full,
    bic_full
  )
)

## ---- garch-daily-calculation ----
garch_calculation <- function(prices, variances) {
  daily <- prices |>
    mutate(day = row_number(), variance = c(NA_real_, variances)) |>
    select(date, day, price, return, variance)
  daily$contribution <- NA_real_
  valid <- is.finite(daily$return) & is.finite(daily$variance) & daily$variance > 0
  daily$contribution[valid] <- -log(daily$variance[valid]) -
    daily$return[valid]^2 / daily$variance[valid]
  daily
}

compact_garch_calculation <- function(daily) {
  display <- daily |>
    mutate(
      date = as.character(date), day = as.character(day),
      price = sprintf("%.2f", price),
      return = ifelse(is.na(return), "--", sprintf("%.10f", return)),
      variance = ifelse(is.na(variance), "--", sprintf("%.10f", variance)),
      contribution = ifelse(is.na(contribution), "--", sprintf("%.6f", contribution))
    )
  omitted <- as_tibble(setNames(rep(list("..."), ncol(display)), names(display)))
  bind_rows(head(display, 6), omitted, tail(display, 2))
}

full_daily <- garch_calculation(sp500, v_full)

stopifnot(isTRUE(all.equal(
  sum(full_daily$contribution, na.rm = TRUE), -nll_full, tolerance = 1e-10
)))

## ---- garch-implementation-check ----
local({
  changed <- u
  changed[3L] <- 2 * u[3L]
  path <- garch_variance(changed, omega_full, alpha_full, beta_full)
  response <- unname(alpha_full * (changed[3L]^2 - u[3L]^2))
  stopifnot(identical(path[1:3], v_full[1:3]),
            isTRUE(all.equal(path[4L], v_full[4L] + response,
                             tolerance = 1e-12)))

  percent_path <- garch_variance(100 * u, 100^2 * omega_full,
                                 alpha_full, beta_full)
  stopifnot(isTRUE(all.equal(percent_path, 100^2 * v_full,
                             tolerance = 1e-12)))
})

## ---- fit-vt-garch ----
nll_garch_vt <- function(par, u, long_run_variance) {
  alpha <- par[1]
  beta <- par[2]

  if (alpha < 0 || beta < 0 || (alpha + beta) >= 1) {
    return(1e12)
  }

  omega <- long_run_variance * (1 - alpha - beta)
  v <- garch_variance(u, omega, alpha, beta)
  valid <- !is.na(v) & v > 0

  if (!any(valid)) {
    return(1e12)
  }

  -sum(-log(v[valid]) - (u[valid]^2) / v[valid])
}

fit_vt <- optim(
  par = c(alpha = 0.2, beta = 0.7),
  fn = nll_garch_vt,
  u = u,
  long_run_variance = long_run_variance,
  method = "L-BFGS-B",
  lower = c(0, 0),
  upper = c(1 - 1e-6, 1 - 1e-6)
)

if (fit_vt$convergence != 0) {
  stop("The variance targeting optimization did not converge.")
}

alpha_vt <- fit_vt$par["alpha"]

beta_vt <- fit_vt$par["beta"]

omega_vt <- long_run_variance * (1 - alpha_vt - beta_vt)

v_vt <- garch_variance(u, omega_vt, alpha_vt, beta_vt)

likelihood_vt <- gaussian_loglik(u, v_vt)

valid_vt <- likelihood_vt$valid

n_vt <- likelihood_vt$n

loglik_vt <- likelihood_vt$value

nll_vt <- nll_garch_vt(fit_vt$par, u, long_run_variance)

loglik_vt_from_conversion <-
  -nll_vt / 2 - n_vt / 2 * log(2 * pi)

stopifnot(isTRUE(all.equal(
  loglik_vt,
  loglik_vt_from_conversion,
  tolerance = 1e-10
)))

theta_vt_in_full <- c(
  omega = unname(omega_vt),
  alpha = unname(alpha_vt),
  beta = unname(beta_vt)
)

nll_vt_from_full <- nll_garch(theta_vt_in_full, u)

stopifnot(isTRUE(all.equal(
  nll_vt,
  nll_vt_from_full,
  tolerance = 1e-10
)))

if (!identical(which(valid_full), which(valid_vt))) {
  stop("Full MLE and variance targeting use different likelihood observations.")
}

if (loglik_full + 1e-8 < loglik_vt) {
  stop("Full MLE has a lower Gaussian log-likelihood than variance targeting.")
}

k_vt <- 2

aic_vt <- -2 * loglik_vt + 2 * k_vt

bic_vt <- -2 * loglik_vt + log(n_vt) * k_vt

ab_vt <- alpha_vt + beta_vt

half_life_vt <- ifelse(ab_vt < 1, log(0.5) / log(ab_vt), NA_real_)

vt_summary <- tibble(
  metric = c(
    "omega",
    "alpha",
    "beta",
    "alpha + beta",
    "half-life in trading days",
    "logLik",
    "n_obs",
    "AIC",
    "BIC"
  ),
  value = c(
    omega_vt,
    alpha_vt,
    beta_vt,
    ab_vt,
    half_life_vt,
    loglik_vt,
    n_vt,
    aic_vt,
    bic_vt
  )
)

## ---- vt-daily-calculation ----
vt_daily <- garch_calculation(sp500, v_vt)

stopifnot(isTRUE(all.equal(
  sum(vt_daily$contribution, na.rm = TRUE), -nll_vt, tolerance = 1e-10
)))

## ---- compare-daily-garch ----
daily_comparison <- compact_garch_calculation(full_daily) |>
  select(date, day, price, return, variance_full = variance) |>
  mutate(variance_targeting = compact_garch_calculation(vt_daily)$variance)

stopifnot(identical(full_daily$date, vt_daily$date))

## ---- fig-garch-vt-contour ----
alpha_grid <- seq(0.22, 0.30, length.out = 100)

beta_grid <- seq(0.66, 0.76, length.out = 100)

objective_surface <- outer(alpha_grid, beta_grid, Vectorize(function(alpha, beta) {
  if (alpha < 0 || beta < 0 || (alpha + beta) >= 0.999) {
    return(NA_real_)
  }

  nll_garch_vt(c(alpha, beta), u = u, long_run_variance = long_run_variance)
}))

proportional_levels <- c(10700, 10750, 10800, 10820, 10830, 10835)

loglik_surface <-
  -objective_surface / 2 - n_vt / 2 * log(2 * pi)

contour_levels <-
  proportional_levels / 2 - n_vt / 2 * log(2 * pi)

contour_lines <- grDevices::contourLines(
  x = beta_grid,
  y = alpha_grid,
  z = t(loglik_surface),
  levels = contour_levels
)

contour_tbl <- bind_rows(lapply(seq_along(contour_lines), function(id) {
  tibble(
    contour_id = id,
    beta = contour_lines[[id]]$x,
    alpha = contour_lines[[id]]$y,
    log_likelihood = contour_lines[[id]]$level
  )
}))

label_candidates <- contour_tbl |>
  filter(
    beta >= 0.662,
    beta <= 0.756,
    alpha >= 0.225,
    alpha <= 0.285
  )

level_tbl <- tibble(
  log_likelihood = contour_levels,
  label_beta_target = c(0.715, 0.730, 0.743, 0.748, 0.752, 0.755)
)

contour_label_tbl <- label_candidates |>
  inner_join(level_tbl, by = "log_likelihood") |>
  group_by(log_likelihood) |>
  slice_min(abs(beta - label_beta_target), n = 1, with_ties = FALSE) |>
  ungroup() |>
  mutate(label = scales::number(log_likelihood, accuracy = 0.1, big.mark = ""))

solution_tbl <- tibble(
  beta = beta_vt,
  alpha = alpha_vt
)

garch_plots[["fig-garch-vt-contour"]] <- contour_tbl |>
  ggplot(aes(beta, alpha)) +
  geom_path(aes(group = contour_id), color = "#1B4E8A", linewidth = 0.5) +
  geom_label(
    data = contour_label_tbl,
    aes(label = label),
    color = "#2F2F2F",
    fill = "white",
    label.size = 0,
    size = 3,
    alpha = 0.9
  ) +
  geom_hline(yintercept = alpha_vt, color = "#B22222", linetype = 2) +
  geom_vline(xintercept = beta_vt, color = "#B22222", linetype = 2) +
  geom_point(
    data = solution_tbl,
    color = "#B22222",
    size = 2.8
  ) +
  coord_cartesian(xlim = c(0.66, 0.76), ylim = c(0.22, 0.30), expand = FALSE) +
  labs(
    x = expression(beta),
    y = expression(alpha),
    caption = "Contour labels show Gaussian log-likelihood values; higher values indicate better fit."
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "none", plot.margin = margin(6, 14, 6, 6))

garch_plots[["fig-garch-vt-contour"]]

## ---- compare-garch ----
comparison_tbl <- bind_rows(
  full_summary |> mutate(model = "Full MLE"),
  vt_summary |> mutate(model = "Variance targeting")
) |>
  pivot_wider(names_from = model, values_from = value) |>
  select(metric, `Full MLE`, `Variance targeting`)

optimization_audit_tbl <- tibble(
  model = c("Full MLE", "Variance targeting"),
  convergence_code = c(fit_full$convergence, fit_vt$convergence),
  proportional_criterion = c(-fit_full$value, -fit_vt$value),
  gaussian_logLik = c(loglik_full, loglik_vt)
)

aic_vt_k3 <- -2 * loglik_vt + 2 * 3

bic_vt_k3 <- -2 * loglik_vt + log(n_vt) * 3

parameter_count_tbl <- tibble(
  specification = c(
    "Full MLE",
    "Variance targeting: conditional count",
    "Variance targeting: count sample-based V_L"
  ),
  quantities_counted = c(
    "omega, alpha, beta",
    "alpha, beta",
    "V_L, alpha, beta"
  ),
  k = c(3, 2, 3),
  AIC = c(aic_full, aic_vt, aic_vt_k3),
  BIC = c(bic_full, bic_vt, bic_vt_k3)
)

## ---- build-volatility-series ----
volatility_tbl <- returns |>
  mutate(
    variance_vt = v_vt,
    volatility_vt = sqrt(variance_vt),
    sample_volatility = sqrt(long_run_variance)
  )

## ---- fig-garch-volatility ----
garch_plots[["fig-garch-volatility"]] <- volatility_tbl |>
  ggplot(aes(date, 100 * volatility_vt)) +
  geom_line(color = "#1B4E8A", linewidth = 0.6) +
  geom_hline(
    aes(yintercept = 100 * sample_volatility),
    color = "#B22222",
    linetype = 2
  ) +
  labs(
    x = "Date",
    y = "Daily volatility",
    caption = "Dashed line: sample daily volatility."
  ) +
  scale_y_continuous(labels = scales::label_percent(accuracy = 0.1, scale = 1)) +
  theme_minimal(base_size = 12)

garch_plots[["fig-garch-volatility"]]

## ---- garch-volatility-forecast ----
last_return <- tail(u, 1)

last_variance <- tail(v_vt, 1)

v_next <- omega_vt + alpha_vt * last_return^2 + beta_vt * last_variance

long_run_vt <- omega_vt / (1 - alpha_vt - beta_vt)

horizon <- 20

forecast_variance <- long_run_vt +
  (alpha_vt + beta_vt)^(seq_len(horizon) - 1) * (v_next - long_run_vt)

forecast_tbl <- tibble(
  horizon = seq_len(horizon),
  variance_forecast = forecast_variance,
  volatility_forecast = sqrt(forecast_variance)
)

## ---- fig-garch-volatility-forecast ----
set.seed(20260923)

simulation_count <- 50000L

simulated_variance <- matrix(NA_real_, nrow = horizon, ncol = simulation_count)

simulated_variance[1, ] <- v_next

for (h in 2:horizon) {
  simulated_return <- sqrt(simulated_variance[h - 1, ]) * rnorm(simulation_count)
  simulated_variance[h, ] <- omega_vt + alpha_vt * simulated_return^2 +
    beta_vt * simulated_variance[h - 1, ]
}

forecast_interval <- forecast_tbl |>
  mutate(
    lower = apply(sqrt(simulated_variance), 1, quantile, probs = 0.025),
    upper = apply(sqrt(simulated_variance), 1, quantile, probs = 0.975),
    trading_day = nrow(returns) + horizon
  )

history_plot <- volatility_tbl |>
  mutate(trading_day = row_number())

forecast_line <- bind_rows(
  tibble(trading_day = nrow(returns), volatility_forecast = sqrt(last_variance)),
  forecast_interval |> select(trading_day, volatility_forecast)
)

year_ticks <- history_plot |>
  group_by(year = format(date, "%Y")) |>
  slice_head(n = 1) |>
  ungroup()

zoom_history <- history_plot |> filter(date >= as.Date("2020-01-01"))

month_ticks <- zoom_history |>
  group_by(month = format(date, "%Y-%m")) |>
  slice_head(n = 1) |>
  ungroup()

panel_levels <- c("Full history", "From January 2020")

history_panels <- bind_rows(
  history_plot |> mutate(panel = panel_levels[1]),
  zoom_history |> mutate(panel = panel_levels[2])
) |>
  mutate(panel = factor(panel, levels = panel_levels))

interval_panels <- bind_rows(lapply(panel_levels, function(view) {
  forecast_interval |> mutate(panel = factor(view, levels = panel_levels))
}))

line_panels <- bind_rows(lapply(panel_levels, function(view) {
  forecast_line |> mutate(panel = factor(view, levels = panel_levels))
}))

forecast_end <- nrow(returns) + horizon

garch_plots[["fig-garch-volatility-forecast"]] <- ggplot() +
  geom_line(
    data = history_panels,
    aes(trading_day, 100 * volatility_vt, color = "Historical"), linewidth = 0.6
  ) +
  geom_ribbon(
    data = interval_panels,
    aes(trading_day, ymin = 100 * lower, ymax = 100 * upper),
    fill = "#CC7A00", alpha = 0.20
  ) +
  geom_line(
    data = line_panels,
    aes(trading_day, 100 * volatility_forecast, color = "Forecast"), linewidth = 0.9
  ) +
  geom_vline(xintercept = nrow(returns), linetype = 3, color = "gray50") +
  geom_hline(
    yintercept = 100 * sqrt(long_run_vt),
    color = "#B22222", linetype = 2
  ) +
  scale_color_manual(values = c("Historical" = "#1B4E8A", "Forecast" = "#CC7A00")) +
  scale_x_continuous(
    breaks = function(limits) {
      ticks <- if (diff(limits) > 500) year_ticks$trading_day else month_ticks$trading_day
      c(ticks, forecast_end)
    },
    labels = function(ticks) {
      date_labels <- if (diff(range(ticks)) > 500) "%Y" else "%b"
      labels <- format(history_plot$date[match(ticks, history_plot$trading_day)], date_labels)
      labels[ticks == forecast_end] <- "T + 20"
      labels
    }
  ) +
  facet_wrap(~ panel, ncol = 1, scales = "free_x") +
  labs(
    x = "Trading-day sequence (T is the final training date)",
    y = "Daily volatility", color = NULL,
    caption = "Dashed horizontal line: long-run volatility. Dotted vertical line: forecast origin."
  ) +
  scale_y_continuous(labels = scales::label_percent(accuracy = 0.1, scale = 1)) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "right")

garch_plots[["fig-garch-volatility-forecast"]]

## ---- garch-diagnostics ----
diag_tbl <- bind_rows(
  tibble(date = returns$date, return = u, variance = v_full, model = "Full MLE"),
  tibble(date = returns$date, return = u, variance = v_vt, model = "Variance targeting")
) |>
  filter(is.finite(variance), variance > 0) |>
  mutate(
    z = return / sqrt(variance), z_squared = z^2,
    model = factor(model, levels = c("Full MLE", "Variance targeting"))
  ) |>
  pivot_longer(c(z, z_squared), names_to = "series", values_to = "value")

diag_tests <- diag_tbl |>
  group_by(model, series) |>
  group_modify(function(.x, .y) {
    test <- stats::Box.test(.x$value, lag = 20, type = "Ljung-Box", fitdf = 0)
    tibble(statistic = unname(test$statistic), p_value = test$p.value)
  }) |>
  ungroup()

## ---- fig-garch-residual-acf ----
acf_tbl <- diag_tbl |>
  group_by(model, series) |>
  group_modify(function(.x, .y) {
    ac <- stats::acf(.x$value, plot = FALSE, lag.max = 20)
    tibble(lag = as.numeric(ac$lag[-1]), acf = as.numeric(ac$acf[-1]),
           limit = 1.96 / sqrt(nrow(.x)))
  }) |>
  ungroup() |>
  mutate(series = factor(series, levels = c("z", "z_squared"),
                         labels = c("Standardized returns", "Squared standardized returns")))

garch_plots[["fig-garch-residual-acf"]] <- acf_tbl |>
  ggplot(aes(lag, acf)) +
  geom_col(width = 0.08, fill = "#1B4E8A") +
  geom_hline(data = distinct(acf_tbl, model, series, limit),
             aes(yintercept = limit), linetype = 2, color = "#B22222") +
  geom_hline(data = distinct(acf_tbl, model, series, limit),
             aes(yintercept = -limit), linetype = 2, color = "#B22222") +
  facet_grid(series ~ model) +
  scale_x_continuous(breaks = c(1, 5, 10, 15, 20)) +
  labs(x = "Lag (trading days)", y = "Autocorrelation") +
  theme_minimal(base_size = 12) +
  theme(
    panel.spacing.x = grid::unit(1.2, "cm"),
    panel.spacing.y = grid::unit(0.6, "cm"),
    panel.border = element_rect(color = "grey65", fill = NA, linewidth = 0.5),
    strip.background = element_rect(fill = "grey95", color = NA)
  )

garch_plots[["fig-garch-residual-acf"]]

## ---- garch-test-data ----
training_end <- max(sp500$date)

test_prices <- readRDS(file.path(garch_data_dir, "evaluation-prices.rds")) |>
  arrange(date) |>
  filter(date > training_end) |>
  slice_head(n = 20)

stopifnot(
  nrow(test_prices) == 20L, !anyDuplicated(test_prices$date),
  all(is.finite(test_prices$price)), all(test_prices$price > 0),
  all(diff(test_prices$date) > 0)
)

test_returns <- test_prices |>
  mutate(
    return = price / lag(price, default = tail(sp500$price, 1)) - 1,
    horizon = row_number(), squared_return = return^2
  )

## ---- garch-test-paths ----
test_garch_paths <- function(omega, alpha, beta, last_variance, model) {
  h <- test_returns$horizon
  first_variance <- omega + alpha * tail(u, 1)^2 + beta * last_variance
  long_run <- omega / (1 - alpha - beta)
  fixed_origin <- long_run + (alpha + beta)^(h - 1) * (first_variance - long_run)
  filtered <- numeric(length(h))
  filtered[1] <- first_variance
  for (i in 2:length(h)) {
    filtered[i] <- omega + alpha * test_returns$return[i - 1]^2 + beta * filtered[i - 1]
  }
  test_returns |>
    mutate(model = model, fixed_origin = as.numeric(fixed_origin), filtered = filtered)
}

test_paths <- bind_rows(
  test_garch_paths(omega_full, alpha_full, beta_full, tail(v_full, 1), "Full MLE"),
  test_garch_paths(omega_vt, alpha_vt, beta_vt, tail(v_vt, 1), "Variance targeting")
) |>
  mutate(model = factor(model, levels = c("Full MLE", "Variance targeting")))

stopifnot(isTRUE(all.equal(
  test_paths$fixed_origin[test_paths$model == "Variance targeting"],
  as.numeric(forecast_variance), tolerance = 1e-12
)))

## ---- fig-garch-test-paths ----
garch_plots[["fig-garch-test-paths"]] <- test_paths |>
  pivot_longer(c(fixed_origin, filtered), names_to = "path", values_to = "variance") |>
  mutate(path = factor(path, levels = c("fixed_origin", "filtered"),
                       labels = c("Forecast at T", "Updated with observed returns"))) |>
  ggplot(aes(date, 100 * sqrt(variance), color = path)) +
  geom_line(linewidth = 0.8) +
  facet_wrap(~ model) +
  scale_color_manual(values = c("#CC7A00", "#1B4E8A")) +
  scale_x_date(date_breaks = "1 week", date_labels = "%b %d") +
  scale_y_continuous(labels = scales::label_percent(accuracy = 0.01, scale = 1)) +
  labs(x = "Test date", y = "Daily volatility", color = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

garch_plots[["fig-garch-test-paths"]]

## ---- garch-daily-refits ----
daily_refits <- refit_garch_daily(
  u, test_returns, theta_full, omega_vt, alpha_vt, beta_vt
)

forecast_comparison <- test_paths |>
  select(date, model, squared_return, fixed_origin, filtered) |>
  pivot_longer(c(fixed_origin, filtered), names_to = "policy", values_to = "forecast") |>
  mutate(policy = ifelse(policy == "fixed_origin", "Original 20-day forecast", "Daily update, fixed parameters")) |>
  bind_rows(daily_refits |> select(date, model, squared_return, policy, forecast)) |>
  mutate(policy = factor(policy, levels = c("Original 20-day forecast",
    "Daily update, fixed parameters", "Daily re-estimation")))

stopifnot(all(is.finite(forecast_comparison$forecast)), all(forecast_comparison$forecast > 0))

first_day_check <- forecast_comparison |>
  filter(date == min(date)) |>
  group_by(model) |>
  summarise(gap = max(forecast) - min(forecast), .groups = "drop")

stopifnot(all(first_day_check$gap < 1e-12))

## ---- fig-garch-test-proxy ----
garch_plots[["fig-garch-test-proxy"]] <- forecast_comparison |>
  ggplot(aes(date)) +
  geom_line(aes(y = 10000 * forecast, color = "Variance forecast"), linewidth = 0.8) +
  geom_line(aes(y = 10000 * squared_return, color = "Observed squared return"), linewidth = 0.35) +
  geom_point(aes(y = 10000 * squared_return, color = "Observed squared return"), size = 1.5) +
  facet_grid(model ~ policy, labeller = labeller(policy = label_wrap_gen(width = 18))) +
  scale_color_manual(values = c("Variance forecast" = "#CC7A00", "Observed squared return" = "#1B4E8A")) +
  scale_x_date(date_breaks = "2 weeks", date_labels = "%b %d") +
  labs(x = "Test date", y = "Daily variance (squared percentage points)", color = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom", panel.spacing = grid::unit(0.7, "cm"),
        strip.text.x = element_text(size = 10),
        panel.border = element_rect(color = "grey65", fill = NA, linewidth = 0.5))

garch_plots[["fig-garch-test-proxy"]]

## ---- garch-test-losses ----
evaluation_summary <- test_paths |>
  group_by(model) |>
  summarise(
    observations = n(),
    qlike = mean(log(fixed_origin) + squared_return / fixed_origin),
    mse = mean((squared_return - fixed_origin)^2),
    mean_forecast = mean(fixed_origin),
    mean_proxy = mean(squared_return),
    .groups = "drop"
  )

policy_scores <- forecast_comparison |>
  group_by(model, policy) |>
  summarise(observations = n(),
    qlike = mean(log(forecast) + squared_return / forecast),
    mse = mean((squared_return - forecast)^2), .groups = "drop")

qlike_best <- as.character(evaluation_summary$model[which.min(evaluation_summary$qlike)])

mse_best <- as.character(evaluation_summary$model[which.min(evaluation_summary$mse)])

loss_reading <- if (qlike_best == mse_best) {
  paste(qlike_best, "has the lower loss under both QLIKE and MSE")
} else {
  paste(qlike_best, "has the lower QLIKE, while", mse_best, "has the lower MSE")
}

update_gains <- policy_scores |>
  select(model, policy, mse) |>
  pivot_wider(names_from = policy, values_from = mse) |>
  mutate(reduction = 100 * (1 - `Daily update, fixed parameters` / `Original 20-day forecast`))

## ---- garch-exposure-decision ----
daily_risk_budget <- 10000

exposure_decision <- forecast_comparison |>
  filter(model == "Variance targeting", date == max(date)) |>
  mutate(
    daily_volatility = sqrt(forecast),
    maximum_exposure = daily_risk_budget / daily_volatility,
    information_date = if_else(
      policy == "Original 20-day forecast", training_end,
      test_returns$date[nrow(test_returns) - 1L]
    )
  ) |>
  select(model, policy, information_date, forecast_date = date,
         daily_volatility, maximum_exposure)

stopifnot(
  nrow(exposure_decision) == 3L, !anyDuplicated(exposure_decision$policy),
  all(exposure_decision$information_date < exposure_decision$forecast_date),
  all(is.finite(exposure_decision$maximum_exposure)),
  all(exposure_decision$maximum_exposure > 0),
  isTRUE(all.equal(exposure_decision$maximum_exposure * exposure_decision$daily_volatility,
                  rep(daily_risk_budget, 3L), tolerance = 1e-12))
)

## ---- garch-long-evaluation ----
extension_prices <- read.csv(file.path(garch_data_dir, "daily-evaluation-prices.csv"),
                             colClasses = c("Date", "numeric")) |>
  as_tibble()
stopifnot(identical(names(extension_prices), c("date", "price")),
          all(is.finite(extension_prices$price) & extension_prices$price > 0),
          all(diff(extension_prices$date) > 0), extension_prices$date[1] == training_end,
          extension_prices$price[1] == tail(sp500$price, 1),
          identical(extension_prices$price[match(test_prices$date, extension_prices$date)],
                    test_prices$price))
extended_history <- bind_rows(select(sp500, date, price), slice(extension_prices, -1)) |>
  mutate(return = price / lag(price) - 1, information_date = lag(date)) |>
  slice(-1)
extended_return <- extended_history$return
assessment <- which(extended_history$date > max(test_prices$date))
benchmark_days <- 20L
benchmark <- vapply(assessment, function(t) {
  mean(extended_return[seq.int(t - benchmark_days, t - 1L)]^2)
}, numeric(1))
full_extended <- garch_variance(extended_return, omega_full, alpha_full, beta_full)
vt_extended <- garch_variance(extended_return, omega_vt, alpha_vt, beta_vt)
overlap <- match(test_returns$date, extended_history$date)
stopifnot(max(abs(full_extended[overlap] - test_paths$filtered[test_paths$model == "Full MLE"]),
              abs(vt_extended[overlap] -
                    test_paths$filtered[test_paths$model == "Variance targeting"])) < 1e-12)
extended_qlike <- extended_history[assessment, ] |>
  transmute(date, information_date, squared_return = return^2,
            trailing_volatility = sqrt(252 * benchmark),
            regime = case_when(trailing_volatility < 0.15 ~ "Calm",
                               trailing_volatility >= 0.25 ~ "Stress",
                               TRUE ~ "Intermediate"),
            `Full MLE` = full_extended[assessment],
            `Variance targeting` = vt_extended[assessment],
            `20-day mean` = benchmark) |>
  pivot_longer(c(`Full MLE`, `Variance targeting`, `20-day mean`),
               names_to = "model", values_to = "forecast") |>
  mutate(qlike = log(forecast) + squared_return / forecast)
stopifnot(all(extended_qlike$information_date < extended_qlike$date),
          all(is.finite(extended_qlike$qlike) & extended_qlike$forecast > 0))
extended_qlike_scores <- bind_rows(extended_qlike, mutate(extended_qlike, regime = "All")) |>
  group_by(regime, model) |>
  summarise(sessions = n(), mean_qlike = mean(qlike), .groups = "drop") |>
  mutate(regime = factor(regime, levels = c("All", "Calm", "Intermediate", "Stress"))) |>
  arrange(regime, mean_qlike)
