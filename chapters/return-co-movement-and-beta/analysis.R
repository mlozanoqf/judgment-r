## ---- return-co-movement-and-beta-block-01 ----
res_current_block <- "return-co-movement-and-beta-block-01"
stock_prices_MA_V <- c("MA", "V") |>
    tq_get(get  = "stock.prices", from = "2015-01-01",
           to   = "2016-12-31") |>
    group_by(symbol)

## ---- mastercard-visa-wealth ----
res_current_block <- "mastercard-visa-wealth"
res_plot_begin("mastercard-visa-wealth")
res_plot_observed <- withVisible({
stock_cumret_MA_V <- stock_prices_MA_V |>
    tq_transmute(adjusted,
                 periodReturn,
                 period = "daily",
                 type = "log",
                 col_rename = "returns") |>
# Create the wealth index.
    mutate(wealth.index = 100 * exp(cumsum(returns)))
ggplot(stock_cumret_MA_V, aes(x = date, y = wealth.index, color = symbol)) +
  geom_line(size = 1, alpha = 0.7) +
    geom_point(aes(x = as.Date("2015-01-01"), y = 100),
             size = 4, col = "black", alpha = 0.5) +
  labs(subtitle = "100 USD investment growth from 2015-01-01 to 2016-12-31.",
       x = "Date", y = "Investment value (USD)", color = "Company") +
  judgment_figure_theme() +
  scale_color_manual(values = c(MA = "#333F50", V = "#C83D3A")) +
  scale_y_continuous(labels = scales::dollar)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("mastercard-visa-wealth", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- return-co-movement-and-beta-block-03 ----
res_current_block <- "return-co-movement-and-beta-block-03"
res_capture("return-co-movement-and-beta-block-03-output-01", {
stock_cumret_MA_V |>
  select(-returns) |>
  spread(symbol, wealth.index) |>
  tail()

})

## ---- mastercard-visa-returns ----
res_current_block <- "mastercard-visa-returns"
res_plot_begin("mastercard-visa-returns")
res_plot_observed <- withVisible({
stock_ret_MA_V <- stock_prices_MA_V |>
    tq_transmute(select     = adjusted,
                 mutate_fun = periodReturn,
                 period     = "daily",
                 type       = "log",
                 col_rename = "returns")
ggplot(stock_ret_MA_V, aes(x = date, y = returns, group = symbol)) +
  geom_line(aes(color = symbol), alpha = 0.6) +
  labs(x = NULL, y = "Daily log return (%)", color = "Company",
       subtitle = "The time-series overlay hides the cross-asset relationship.") +
  judgment_figure_theme() +
  scale_color_manual(values = c(MA = "#333F50", V = "#C83D3A")) +
  scale_y_continuous(labels = scales::percent)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("mastercard-visa-returns", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- mastercard-visa-scatter ----
res_current_block <- "mastercard-visa-scatter"
res_plot_begin("mastercard-visa-scatter")
res_plot_observed <- withVisible({
stock_ret_MA_V  |>
  spread(key = symbol, value = returns) |>
  ggplot(aes(x = V, y = MA)) +
  geom_point(color = "blue", alpha = 0.4) +
  geom_smooth(method = "lm", color = "black") +
  labs(x = "Visa daily log return (decimal)",
       y = "Mastercard daily log return (decimal)") +
  theme_tq()

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("mastercard-visa-scatter", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- return-co-movement-and-beta-block-06 ----
res_current_block <- "return-co-movement-and-beta-block-06"
reg <- stock_ret_MA_V |>
  spread(key = symbol, value = returns)
res_capture("return-co-movement-and-beta-block-06-output-03", {
lm(MA ~ V, data = reg) |>
summary()

})

## ---- return-co-movement-and-beta-normal-equation-example ----
res_current_block <- "return-co-movement-and-beta-normal-equation-example"
normal_equation_example <- local({
  visa <- c(-1, 0, 2)
  mastercard <- c(-0.32, 0.23, 1.19)
  X <- cbind(1, visa)
  A <- crossprod(X)
  b <- crossprod(X, mastercard)
  coefficients <- solve(A, b)
  fitted <- X %*% coefficients
  residual <- mastercard - fitted
  list(A = A, b = b, coefficients = coefficients, fitted = fitted,
       residual = residual, residual_products = crossprod(X, residual))
})

## ---- return-co-movement-and-beta-block-07 ----
res_current_block <- "return-co-movement-and-beta-block-07"
res_capture("return-co-movement-and-beta-block-07-output-00", {
filter(reg, date == "2015-04-22")

})

## ---- return-co-movement-and-beta-block-08 ----
res_current_block <- "return-co-movement-and-beta-block-08"
res_capture("return-co-movement-and-beta-block-08-output-00", {
cor(reg$MA, reg$V)

})

## ---- mastercard-visa-return-series ----
res_current_block <- "mastercard-visa-return-series"
res_plot_begin("mastercard-visa-return-series")
res_plot_observed <- withVisible({
stock_ret_MA_V  |>
  spread(key = symbol, value = returns) |>
  ggplot(aes(x = V, y = MA)) +
  geom_point(color = "blue", alpha = 0.4) +
  geom_smooth(method = "lm", color = "black") +
  geom_abline(intercept = 0, color = "red") +
  labs(x = "Visa daily log return (decimal)",
       y = "Mastercard daily log return (decimal)") +
  theme_tq()

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("mastercard-visa-return-series", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- return-co-movement-and-beta-block-10 ----
res_current_block <- "return-co-movement-and-beta-block-10"
res_capture("return-co-movement-and-beta-block-10-output-01", {
lm(V ~ MA, data = reg) |>
    summary()

})

## ---- return-co-movement-and-beta-block-11 ----
res_current_block <- "return-co-movement-and-beta-block-11"
comparison_start <- as.Date("2012-06-01")
comparison_end <- as.Date("2015-11-30")
portfolio_origin <- comparison_start - 1
R_stocks <- c("NEM", "AMCR", "CLX", "VTR", "KR", "TXN", "F", "TXT",
              "KLAC", "VOD") |>
  tq_get(get = "stock.prices", from = "2010-01-01",
         to = "2015-12-31") |>
  group_by(symbol) |>
  tq_transmute(select     = adjusted,
               mutate_fun = periodReturn,
               period     = "monthly",
               col_rename = "R_stocks") |>
  filter(date >= comparison_start, date <= comparison_end)
res_capture("return-co-movement-and-beta-block-11-output-02", {
R_stocks

})

## ---- return-co-movement-and-beta-block-12 ----
res_current_block <- "return-co-movement-and-beta-block-12"
market_levels <- read.csv(file.path(res_input_dir, "sp500tr-month-end.csv"))
market_levels$date <- as.Date(market_levels$date)
stopifnot(nrow(market_levels) == 43L, all(diff(market_levels$date) > 0),
          all(is.finite(market_levels$close)), all(market_levels$close > 0),
          identical(format(market_levels$date, "%Y-%m"),
            format(seq(as.Date("2012-05-01"), comparison_end, by = "month"), "%Y-%m")))
R_market <- market_levels |>
  transmute(date, R_market = close / lag(close) - 1) |>
  filter(date >= comparison_start, date <= comparison_end)
res_capture("return-co-movement-and-beta-block-12-output-02", {
R_market

})

## ---- return-co-movement-and-beta-price-comparison ----
R_market_price <- "^GSPC" |>
  tq_get(get  = "stock.prices", from = "2010-01-01",
         to   = "2015-12-31") |>
    tq_transmute(select     = adjusted,
                 mutate_fun = periodReturn,
                 period     = "monthly",
                 col_rename = "price_return") |>
    filter(date >= comparison_start, date <= comparison_end)
stopifnot(identical(R_market_price$date, R_market$date))
klac_months <- filter(R_stocks, symbol == "KLAC") |>
  arrange(date) |>
  left_join(R_market, by = "date") |>
  left_join(R_market_price, by = "date")
stopifnot(identical(klac_months$date, R_market$date))
klac_benchmark_comparison <- data.frame(
  benchmark = c("Price index", "Total-return index"),
  beta = c(unname(coef(lm(R_stocks ~ price_return, data = klac_months))[2L]),
           unname(coef(lm(R_stocks ~ R_market, data = klac_months))[2L])))


## ---- return-co-movement-and-beta-block-13 ----
res_current_block <- "return-co-movement-and-beta-block-13"
R_stocks_market <- left_join(R_stocks, R_market, by = c("date" = "date"))
stopifnot(nrow(R_stocks_market) == 420L, nrow(R_market) == 42L,
          all(table(R_stocks_market$symbol) == 42L),
          all(is.finite(R_stocks_market$R_stocks)),
          all(is.finite(R_stocks_market$R_market)))
res_capture("return-co-movement-and-beta-block-13-output-02", {
R_stocks_market

})

## ---- return-co-movement-and-beta-block-14 ----
res_current_block <- "return-co-movement-and-beta-block-14"
R_capm <- R_stocks_market |>
  tq_performance(Ra = R_stocks,
                 Rb = R_market,
                 performance_fun = table.CAPM,
                 digits = 12) |>
select(symbol, Alpha, Beta, `R-squared`)
residual_sd <- R_stocks_market |>
  group_by(symbol) |>
  summarise(monthly_sd = sigma(lm(R_stocks ~ R_market)), .groups = "drop")
stopifnot(isTRUE(all.equal(R_capm$Beta[R_capm$symbol == "KLAC"],
                          klac_benchmark_comparison$beta[2L])))
res_capture("return-co-movement-and-beta-block-14-output-02", {
R_capm

})

## ---- stock-and-market-returns ----
res_current_block <- "stock-and-market-returns"
res_plot_begin("stock-and-market-returns")
res_plot_observed <- withVisible({
R_stocks_market$symbol <-
  factor(R_stocks_market$symbol, levels =
           unique(R_stocks_market$symbol))
R_stocks_market |>
  ggplot(aes(x = R_market, y = R_stocks, color = symbol)) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm", se = FALSE, size = 2) +
  facet_wrap(~symbol, ncol = 5) +
  geom_abline(intercept = 0, color = "black", linetype = 1) +
  judgment_figure_theme() +
  scale_x_continuous(breaks = c(-0.04, 0.02, 0.08),
                     labels = scales::label_number(accuracy = 0.01)) +
  labs(x = "Monthly S&P 500 total return (decimal)",
       y = "Monthly adjusted-price stock return (decimal)") +
  theme(legend.position = "none", legend.title = element_blank(),
        panel.spacing.x = grid::unit(1, "lines"))

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("stock-and-market-returns", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- return-co-movement-and-beta-block-16 ----
res_current_block <- "return-co-movement-and-beta-block-16"
res_capture("return-co-movement-and-beta-block-16-output-01", {
R_stocks_market |>
    tq_performance(Ra = R_stocks, Rb = NULL,
                   performance_fun = table.AnnualizedReturns) |>
arrange(`AnnualizedSharpe(Rf=0%)`)

})

## ---- annual-risk-return ----
res_current_block <- "annual-risk-return"
res_plot_begin("annual-risk-return")
res_plot_observed <- withVisible({
R_stocks_market_stats <- R_stocks_market |>
    tq_performance(Ra = R_stocks, Rb = NULL,
                   performance_fun = table.AnnualizedReturns) |>
# Mean variance plot.
  ggplot(aes(x = AnnualizedStdDev, y = AnnualizedReturn, color = symbol)) +
  geom_point(size = 5) +
  geom_abline(intercept = 0, color = "red") +
  ggrepel::geom_text_repel(
    segment.alpha = 0.3,
    aes(label = paste0(symbol, "\n", round(`AnnualizedSharpe(Rf=0%)`, 3))),
    color = "black", size = 3.2, seed = 13, max.overlaps = Inf,
    min.segment.length = 0) +
  scale_y_continuous(labels = scales::percent,
                     expand = expansion(mult = c(0.16, 0.20))) +
  scale_x_continuous(labels = scales::percent,
                     expand = expansion(mult = c(0.08, 0.12))) +
  labs(subtitle = "Labels show CAGR / annualized volatility.",
       x = "Annualized volatility", y = "Annualized return") +
  theme_tq() +
  theme(legend.position = "none", legend.title = element_blank())
R_stocks_market_stats

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("annual-risk-return", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- cagr-volatility-ranking ----
res_current_block <- "cagr-volatility-ranking"
res_plot_begin("cagr-volatility-ranking")
res_plot_observed <- withVisible({
R_stocks_market_stats <- R_stocks_market |>
    tq_performance(Ra = R_stocks, Rb = NULL,
                   performance_fun = table.AnnualizedReturns) |>
  rename("Sharpe" = `AnnualizedSharpe(Rf=0%)`) |>
  ggplot(aes(x = symbol, y = Sharpe, fill = Sharpe)) +
  geom_bar(stat = "identity") +
  scale_fill_gradient(low = "red", high = "blue") +
  labs(x = "Company", y = "CAGR / annualized volatility", fill = "CAGR / vol.") +
  judgment_figure_theme(legend_position = "right")
R_stocks_market_stats

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("cagr-volatility-ranking", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- equal-weight-monthly-returns ----
res_current_block <- "equal-weight-monthly-returns"
res_plot_begin("equal-weight-monthly-returns")
res_plot_observed <- withVisible({
wts <- c(0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1)
portfolio_returns_monthly <- R_stocks_market |>
    tq_portfolio(assets_col  = symbol,
                 returns_col = R_stocks,
                 weights     = wts,
                 col_rename  = "Ra")
portfolio_returns_monthly |>
  # Visualization.
  ggplot(aes(x = date, y = Ra)) +
  geom_bar(stat = "identity", fill = "blue") +
  labs(subtitle = "10% in each one of the 10 assets.",
       caption = "The fitted line summarizes the sample trend in monthly portfolio returns.",
       x = "", y = "Monthly returns") +
  geom_smooth(method = "lm", color = "red") +
  theme_tq() +
  scale_color_tq() +
  scale_y_continuous(labels = scales::percent)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("equal-weight-monthly-returns", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- equal-weight-wealth ----
res_current_block <- "equal-weight-wealth"
res_plot_begin("equal-weight-wealth")
res_plot_observed <- withVisible({
portfolio_growth_monthly <- R_stocks_market |>
    tq_portfolio(assets_col   = symbol,
                 returns_col  = R_stocks,
                 weights      = wts,
                 col_rename   = "investment.growth",
                 wealth.index = TRUE) |>
    mutate(investment.growth = investment.growth * 10000)
portfolio_growth_monthly |>
  ggplot(aes(x = date, y = investment.growth)) +
  geom_line(size = 2, color = "blue") +
  geom_point(aes(x = portfolio_origin, y = 10000),
             size = 4, col = "black", alpha = 0.4) +
  labs(subtitle = "10% in each one of the 10 assets.",
      caption = "Investment growth summarizes the portfolio path.",
      x = "", y = "Month-end portfolio value (USD)") +
  geom_smooth(method = "loess", color = "black") +
  theme_tq() +
  scale_color_tq() +
  scale_y_continuous(labels = scales::dollar)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("equal-weight-wealth", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- return-co-movement-and-beta-block-21 ----
res_current_block <- "return-co-movement-and-beta-block-21"
res_capture("return-co-movement-and-beta-block-21-output-01", {
R_stocks_market |>
  tq_performance(Ra = R_stocks, Rb = NULL,
                   performance_fun = table.AnnualizedReturns) |>
  arrange(`AnnualizedSharpe(Rf=0%)`) |>
  left_join(R_capm, by = 'symbol')  |>
  select(symbol, `AnnualizedSharpe(Rf=0%)`, Beta)

})

## ---- return-co-movement-and-beta-block-22 ----
res_current_block <- "return-co-movement-and-beta-block-22"
rank_data <- R_stocks_market |>
  tq_performance(Ra = R_stocks, Rb = NULL,
                 performance_fun = table.AnnualizedReturns) |>
  ungroup() |>
  left_join(R_capm, by = "symbol")
stocks <- rank_data |>
  arrange(`AnnualizedSharpe(Rf=0%)`, symbol) |>
  pull(symbol) |>
  as.character()
beta_order <- rank_data |>
  arrange(Beta, symbol) |>
  pull(symbol) |>
  as.character()
beta_weights <- setNames(c(rep(0, 6), 0.1, 0.2, 0.3, 0.4), beta_order)
weights <- c(rep(0.1, 10),                  # equally weighted
             rep(0, 6), 0.1, 0.2, 0.3, 0.4, # CAGR / volatility increasing
             unname(beta_weights[stocks]))  # beta increasing
weights_table <-  tibble(stocks) |>
    tq_repeat_df(n = 3) |>
    bind_cols(tibble(weights)) |>
    group_by(portfolio)
initial_portfolio_betas <- ungroup(weights_table) |>
  left_join(R_capm, by = c("stocks" = "symbol")) |>
  group_by(portfolio) |>
  summarise(beta = sum(weights * Beta), .groups = "drop")

## ---- return-co-movement-and-beta-block-23 ----
res_current_block <- "return-co-movement-and-beta-block-23"
stock_returns_monthly_multi <- R_stocks_market |>
    mutate(symbol = as.character(symbol)) |>
    tq_repeat_df(n = 3)
portfolio_growth_monthly_multi <- stock_returns_monthly_multi |>
    tq_portfolio(assets_col   = symbol,
                 returns_col  = R_stocks,
                 weights      = weights_table,
                 col_rename   = "investment.growth",
                 wealth.index = TRUE) |>
    mutate(investment.growth = investment.growth * 10000)
res_capture("portfolio-wealth-comparison", {
portfolio_growth_monthly_multi |>
  ggplot(aes(x = date, y = investment.growth, color = factor(portfolio))) +
    geom_line(size = 2) +
    geom_point(aes(x = portfolio_origin, y = 10000),
             size = 4, col = "black", alpha = 0.4) +
    labs(title = "Portfolio growth of $10,000",
         caption = "Portfolio 2 has the highest terminal value in this sample.",
         x = "", y = "Month-end portfolio value (USD)",
         color = "Portfolio") +
    geom_smooth(method = "loess") +
    judgment_figure_theme() +
    scale_color_tq(labels = c("1 Equal weight", "2 CAGR / vol. tilt", "3 Beta tilt")) +
    guides(color = guide_legend(nrow = 1)) +
    scale_y_continuous(labels = scales::dollar)

})
