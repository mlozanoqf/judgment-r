## ---- pmf-prices-returns-block-01 ----
res_current_block <- "pmf-prices-returns-block-01"
res_capture("pmf-prices-returns-block-01-output-00", {
log(110/100)

})
res_capture("pmf-prices-returns-block-01-output-01", {
log(12/10)

})

## ---- fig-pmf-prices-returns-dspnsetr ----
res_current_block <- "fig-pmf-prices-returns-dspnsetr"
res_plot_begin("fig-pmf-prices-returns-dspnsetr")
res_plot_observed <- withVisible({
equity_daily_all <- equity_prices |>
  group_by(symbol) |>
  ggplot(aes(x = date, y = adjusted, color = symbol)) +
  geom_line(size = 1) +
  labs(x = "", y = "Adjusted prices", color = "") +
  scale_y_continuous(labels = scales::dollar) +
  scale_x_date(breaks = as.Date(paste0(2021:2025, "-01-01")), date_labels = "%Y") +
  judgment_figure_theme() +
  scale_color_manual(values = equity_company_colors)
equity_daily_all

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-dspnsetr", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-pmf-prices-returns-dspetr ----
res_current_block <- "fig-pmf-prices-returns-dspetr"
res_plot_begin("fig-pmf-prices-returns-dspetr")
res_plot_observed <- withVisible({
equity_daily <- equity_daily_all +
  facet_wrap(~ symbol, ncol = 2, scales = "free_y") +
  theme(legend.position = "none", legend.title = element_blank())
equity_daily

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-dspetr", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-prices-returns-block-04 ----
res_current_block <- "pmf-prices-returns-block-04"
equity_annual_returns <- equity_period_returns(equity_history, "yearly") |>
  rename(yearly.returns = period_return)
res_capture("pmf-prices-returns-block-04-output-02", {
equity_annual_returns

})

## ---- fig-pmf-prices-returns-far ----
res_current_block <- "fig-pmf-prices-returns-far"
res_plot_begin("fig-pmf-prices-returns-far")
res_plot_observed <- withVisible({
equity_annual_returns |>
  filter(lubridate::year(date) >= 2022) |>
  ggplot(aes(x = factor(lubridate::year(date)), y = yearly.returns, fill = symbol)) +
  geom_col() +
  geom_hline(yintercept = 0, color = "black") +
  scale_y_continuous(labels = scales::percent) +
  labs(y = "Annual returns", x = "") +
  facet_wrap(~ symbol, ncol = 2, scales = "fixed") +
  judgment_figure_theme() +
  scale_fill_manual(values = equity_company_colors) +
  theme(legend.position = "none", legend.title = element_blank())

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-far", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-prices-returns-block-06 ----
res_current_block <- "pmf-prices-returns-block-06"
investment = 100
amzn_yearly <- equity_annual_returns |>
  filter(symbol == "AMZN") |> pull(yearly.returns)
AMZN_cum_percentage = prod(1 + amzn_yearly) - 1
AMZN_cum_usd = investment * (1 + AMZN_cum_percentage)
res_capture("pmf-prices-returns-block-06-output-07", {
AMZN_cum_percentage

})
res_capture("pmf-prices-returns-block-06-output-08", {
AMZN_cum_usd

})

## ---- pmf-prices-returns-block-07 ----
res_current_block <- "pmf-prices-returns-block-07"
AMZN_arith_mean_retun = mean(amzn_yearly)
res_capture("pmf-prices-returns-block-07-output-02", {
AMZN_arith_mean_retun

})

## ---- pmf-prices-returns-block-08 ----
res_current_block <- "pmf-prices-returns-block-08"
res_capture("pmf-prices-returns-block-08-output-00", {
investment * prod(rep(1 + AMZN_arith_mean_retun, length(amzn_yearly)))

})

## ---- pmf-prices-returns-block-09 ----
res_current_block <- "pmf-prices-returns-block-09"
res_capture("pmf-prices-returns-block-09-output-00", {
investment * (1 + AMZN_arith_mean_retun) ^ length(amzn_yearly)

})

## ---- pmf-prices-returns-block-10 ----
res_current_block <- "pmf-prices-returns-block-10"
AMZN_geom_mean_retun = prod(1 + amzn_yearly) ^ (1 / length(amzn_yearly)) - 1
res_capture("pmf-prices-returns-block-10-output-02", {
AMZN_geom_mean_retun

})

## ---- pmf-prices-returns-block-11 ----
res_current_block <- "pmf-prices-returns-block-11"
res_capture("pmf-prices-returns-block-11-output-00", {
investment * prod(rep(1 + AMZN_geom_mean_retun, length(amzn_yearly)))

})

## ---- pmf-prices-returns-block-12 ----
res_current_block <- "pmf-prices-returns-block-12"
res_capture("pmf-prices-returns-block-12-output-00", {
investment * (1 + AMZN_geom_mean_retun) ^ length(amzn_yearly)

})

## ---- fig-pmf-prices-returns-ycurafv ----
res_current_block <- "fig-pmf-prices-returns-ycurafv"
res_plot_begin("fig-pmf-prices-returns-ycurafv")
res_plot_observed <- withVisible({
equity_annual_returns <- equity_period_returns(equity_history, "yearly") |>
  rename(yearly.returns = period_return)
equity_annual_cum_returns <- equity_annual_returns |>
  mutate(cr = 100*cumprod(1 + yearly.returns)) |>
  bind_rows(
    equity_annual_returns |>
      distinct(symbol) |>
      mutate(date = as.Date("2020-12-31"),
             yearly.returns = 0,
             cr = 100)
  ) |>
  arrange(symbol, date) |>
# Plot the results.
  ggplot(aes(x = factor(lubridate::year(date)), y = cr, fill = symbol)) + geom_col() +
  scale_x_discrete(labels = c("2020" = "Base", "2021" = "2021", "2022" = "2022",
                              "2023" = "2023", "2024" = "2024", "2025" = "2025")) +
  labs(subtitle = "100 USD investment growth from 2021-01-01 to 2025-12-31.",
  x = "", y = "USD value at the end of the year", fill = NULL) +
  scale_y_continuous(labels = scales::dollar) +
  facet_wrap(~ symbol, ncol = 2, scales = "fixed") +
  judgment_figure_theme() +
  scale_fill_manual(values = equity_company_colors) +
  theme(legend.position = "none", legend.title = element_blank())
equity_annual_cum_returns

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-ycurafv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-equity-monthly ----
res_current_block <- "pmf-equity-monthly"
equity_monthly_returns <- equity_period_returns(equity_history, "monthly") |>
  rename(monthly.returns = period_return)

## ---- fig-pmf-prices-returns-fmrafv ----
res_current_block <- "fig-pmf-prices-returns-fmrafv"
res_plot_begin("fig-pmf-prices-returns-fmrafv")
res_plot_observed <- withVisible({
ggplot(equity_monthly_returns, aes(x = date,
       y = monthly.returns, fill = symbol)) +
  geom_col() +
  geom_hline(yintercept = 0, color = "black") +
  scale_y_continuous(labels = scales::percent) +
  labs(y = "Monthly returns", x = "") +
  scale_x_date(breaks = as.Date(paste0(2021:2025, "-01-01")), date_labels = "%Y") +
  facet_wrap(~ symbol, ncol = 2, scales = "fixed") +
  judgment_figure_theme() +
  scale_fill_manual(values = equity_company_colors) +
  theme(legend.position = "none", legend.title = element_blank())

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-fmrafv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-pmf-prices-returns-mcur ----
res_current_block <- "fig-pmf-prices-returns-mcur"
res_plot_begin("fig-pmf-prices-returns-mcur")
res_plot_observed <- withVisible({
equity_monthly_cum_returns <- equity_monthly_returns |>
  group_by(symbol) |>
  mutate(cr = 100 * cumprod(1 + monthly.returns))
equity_monthly_cum_returns <- bind_rows(
  equity_monthly_returns |>
    distinct(symbol) |>
    mutate(date = as.Date("2020-12-31"),
           monthly.returns = 0,
           cr = 100),
  equity_monthly_cum_returns
) |>
  arrange(symbol, date)
equity_monthly_all <- equity_monthly_cum_returns |>
ggplot(aes(x = date, y = cr, color = symbol)) +
  geom_line(size = 1) +
  geom_point(data = equity_monthly_cum_returns |>
               filter(date == as.Date("2020-12-31")),
             size = 4, col = "black", alpha = 0.5) +
  labs(subtitle = "100 USD investment growth from 2021-01-01 to 2025-12-31.",
         x = "", y = "USD value at the end of the month", color = "") +
  scale_x_date(breaks = as.Date(paste0(2021:2025, "-01-01")), date_labels = "%Y") +
  scale_y_continuous(labels = scales::dollar) +
  judgment_figure_theme() +
  scale_color_manual(values = equity_company_colors)
equity_monthly_all

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-mcur", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-pmf-prices-returns-mcurafv ----
res_current_block <- "fig-pmf-prices-returns-mcurafv"
res_plot_begin("fig-pmf-prices-returns-mcurafv")
res_plot_observed <- withVisible({
equity_monthly <- equity_monthly_all +
  facet_wrap(~ symbol, ncol = 2, scales = "free_y") +
  theme(legend.position = "none", legend.title = element_blank())
equity_monthly

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-mcurafv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-prices-returns-drawdowns ----
daily_wealth <- equity_history |>
  group_by(symbol) |>
  mutate(wealth = 100 * adjusted / first(adjusted)) |>
  ungroup()
monthly_check <- left_join(equity_monthly_cum_returns,
  select(daily_wealth, symbol, date, wealth), by = c("symbol", "date"))
stopifnot(max(abs(monthly_check$wealth - monthly_check$cr)) < 1e-9)
equity_drawdowns <- daily_wealth |>
  group_by(symbol) |>
  group_modify(function(prices, key) {
    wealth <- prices$wealth
    high <- cummax(wealth)
    drawdown <- wealth / high - 1
    valley <- which.min(drawdown)
    peak <- tail(which(wealth[seq_len(valley)] == high[valley]), 1L)
    recovery <- which(seq_along(wealth) > valley & wealth >= wealth[peak])[1L]
    tibble(peak_date = prices$date[peak], peak_wealth = wealth[peak],
           valley_date = prices$date[valley], valley_wealth = wealth[valley],
           maximum_drawdown = drawdown[valley],
           recovery_date = prices$date[recovery],
           recovery_wealth = wealth[recovery],
           recovery_days = as.integer(prices$date[recovery] - prices$date[valley]),
           final_wealth = tail(wealth, 1L))
  }) |>
  ungroup()

## ---- fig-pmf-prices-returns-dspnsetra ----
res_current_block <- "fig-pmf-prices-returns-dspnsetra"
res_plot_begin("fig-pmf-prices-returns-dspnsetra")
res_plot_observed <- withVisible({
equity_daily_all

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-dspnsetra", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-prices-return-scenario-moments ----
res_current_block <- "pmf-prices-return-scenario-moments"
scenario_return_moments <- local({
  probability <- c(0.20, 0.50, 0.30)
  monthly_return <- c(-0.10, 0.02, 0.12)
  expected_return <- sum(probability * monthly_return)
  variance <- sum(probability * (monthly_return - expected_return)^2)
  c(mean = expected_return, variance = variance,
    standard_deviation = sqrt(variance))
})

## ---- fig-pmf-prices-returns-fmradv ----
res_current_block <- "fig-pmf-prices-returns-fmradv"
res_plot_begin("fig-pmf-prices-returns-fmradv")
res_plot_observed <- withVisible({
ggplot(equity_monthly_returns, aes(x = monthly.returns, fill = symbol)) +
  geom_density(alpha = 0.5) +
  geom_hline(yintercept = 0, color = palette_light()[[1]]) +
  labs(x = "Monthly return (decimal)", y = "Density (per unit decimal return)",
       fill = NULL) +
  judgment_figure_theme() +
  scale_fill_manual(values = equity_company_colors)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-fmradv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-pmf-prices-returns-fmradafv ----
res_current_block <- "fig-pmf-prices-returns-fmradafv"
res_plot_begin("fig-pmf-prices-returns-fmradafv")
res_plot_observed <- withVisible({
ggplot(equity_monthly_returns, aes(x = monthly.returns, fill = symbol)) +
  geom_density(alpha = 0.5) +
  geom_hline(yintercept = 0, color = "black") +
  labs(x = "Monthly return (decimal)", y = "Density (per unit decimal return)",
       fill = NULL) +
  judgment_figure_theme() +
  scale_fill_manual(values = equity_company_colors) +
  facet_wrap(~ symbol, ncol = 2) +
  theme(legend.position = "none", legend.title = element_blank())

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-fmradafv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-pmf-prices-returns-fmrdpy ----
res_current_block <- "fig-pmf-prices-returns-fmrdpy"
res_plot_begin("fig-pmf-prices-returns-fmrdpy")
res_plot_observed <- withVisible({
equity_monthly_returns |>
  mutate(year = as.factor(year(date))) |>
  ggplot(aes(x = monthly.returns, fill = symbol)) +
  geom_density(alpha = 0.5) +
  geom_hline(yintercept = 0) +
  labs(x = "Monthly return (decimal)", y = "Density (per unit decimal return)",
       fill = NULL) +
  judgment_figure_theme() +
  scale_fill_manual(values = equity_company_colors) +
  facet_wrap(~ year, ncol = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-fmrdpy", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-prices-returns-block-21 ----
res_current_block <- "pmf-prices-returns-block-21"
equity_stats <- equity_monthly_returns |>
summarise(mean = mean(monthly.returns), sd = sd(monthly.returns),
          sr = mean/sd, iqr = IQR(monthly.returns))
res_capture("pmf-prices-returns-block-21-output-02", {
equity_stats

})

## ---- fig-pmf-prices-returns-fthtrthtr ----
res_current_block <- "fig-pmf-prices-returns-fthtrthtr"
res_plot_begin("fig-pmf-prices-returns-fthtrthtr")
res_plot_observed <- withVisible({
equity_stats |>
  ggplot(aes(x = sd, y = mean, color = symbol)) +
  geom_point(size = 5) +
  geom_text(aes(label = paste0(round(sr, 3))),
            vjust = 2, color = "black", size = 3.5) +
  scale_y_continuous(expand = expansion(mult = c(.22, .10))) +
  scale_x_continuous(expand = expansion(mult = c(.12, .12))) +
  labs(subtitle = "Numerical values represent return per unit of risk.",
       x = "Monthly standard deviation (decimal)", y = "Mean monthly return (decimal)",
       color = NULL) +
  judgment_figure_theme() +
  scale_color_manual(values = equity_company_colors)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-fthtrthtr", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-prices-returns-google-mean-precision ----
res_current_block <- "pmf-prices-returns-google-mean-precision"
google_returns <- equity_monthly_returns |>
  ungroup() |>
  filter(symbol == "GOOG") |>
  pull(monthly.returns)
google_mean_precision <- data.frame(
  n = length(google_returns),
  mean_return = mean(google_returns),
  sample_sd = sd(google_returns)
)
google_mean_precision$standard_error <-
  google_mean_precision$sample_sd / sqrt(google_mean_precision$n)

## ---- fig-pmf-prices-returns-ri ----
res_current_block <- "fig-pmf-prices-returns-ri"
res_plot_begin("fig-pmf-prices-returns-ri")
res_plot_observed <- withVisible({
set.seed(13)
less_risky <- data.frame(return = rnorm(10000, 0, 0.01))
more_risky <- data.frame(return = rnorm(10000, 0, 0.02))
less_risky$asset <- 'Less risky asset'
more_risky$asset <- 'Riskier asset'
assets <- rbind(less_risky, more_risky)
sample_size <- google_mean_precision$n
repetitions <- 10000L
draw_monthly_means <- function(sigma) {
  draws <- rnorm(repetitions * sample_size, mean = 0, sd = sigma)
  rowMeans(matrix(draws, nrow = repetitions, ncol = sample_size,
                  byrow = TRUE))
}
simulated_sample_means <- data.frame(
  return = c(draw_monthly_means(0.01), draw_monthly_means(0.02)),
  asset = rep(c("Less risky asset", "Riskier asset"), each = repetitions)
)
plot_groups <- c("Individual monthly returns", paste0("Means of ", sample_size, "-month samples"))
return_distributions <- rbind(
  transform(assets, quantity = plot_groups[1]),
  transform(simulated_sample_means, quantity = plot_groups[2])
)
return_distributions$quantity <- factor(return_distributions$quantity,
                                        levels = plot_groups)
ggplot(return_distributions, aes(return, colour = asset, fill = asset)) +
  geom_density(alpha = 0.2, linewidth = 0.7) +
  facet_wrap(~ quantity, scales = "free_y") +
  scale_x_continuous(labels = scales::label_percent()) +
  scale_colour_manual(values = c("#2E647A", "#A54B22")) +
  scale_fill_manual(values = c("#2E647A", "#A54B22")) +
  labs(x = "Monthly return (%)", y = "Density (per unit decimal return)",
       colour = NULL, fill = NULL) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-prices-returns-ri", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value
