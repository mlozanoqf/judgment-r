## ---- portfolio-allocation-block-01 ----
res_current_block <- "portfolio-allocation-block-01"
FANG_monthly_returns <- FANG |>
    group_by(symbol) |>
    tq_transmute(select     = adjusted,
                 mutate_fun = periodReturn,
                 period     = "monthly",
                 type       = "arithmetic")
res_capture("portfolio-allocation-block-01-output-02", {
FANG_monthly_returns

})

## ---- portfolio-allocation-block-02 ----
res_current_block <- "portfolio-allocation-block-02"
fang <- FANG_monthly_returns |>
  tbl_xts(spread_by = "symbol")
res_capture("portfolio-allocation-block-02-output-02", {
head(fang)

})

## ---- portfolio-allocation-block-03 ----
res_current_block <- "portfolio-allocation-block-03"
res_capture("portfolio-allocation-block-03-output-00", {
cor(fang)

})

## ---- portfolio-allocation-frontier ----
fang_frontier_check <- local({
  sample_returns <- as.matrix(fang)
  mu_hat <- colMeans(sample_returns)
  Sigma_hat <- cov(sample_returns)
  equal <- rep(1 / length(mu_hat), length(mu_hat))
  target <- drop(crossprod(mu_hat, equal))

  K <- cbind(mu_hat, rep(1, length(mu_hat)))
  directions <- solve(Sigma_hat, K)
  multipliers <- solve(crossprod(K, directions), c(target, 1))
  weights <- drop(directions %*% multipliers)
  volatility <- sqrt(drop(crossprod(weights, Sigma_hat %*% weights)))
  equal_volatility <- sqrt(drop(crossprod(equal, Sigma_hat %*% equal)))
  list(target = target, weights = weights, volatility = volatility,
       equal_volatility = equal_volatility)
})

## ---- portfolio-allocation-block-04 ----
res_current_block <- "portfolio-allocation-block-04"
port_spec <- portfolio.spec(colnames(fang))
res_capture("portfolio-allocation-block-04-output-02", {
port_spec

})

## ---- portfolio-allocation-block-05 ----
res_current_block <- "portfolio-allocation-block-05"
port_spec <- add.constraint(portfolio = port_spec, type = "weight_sum",
                            min_sum = 0.99, max_sum = 1.01)
res_capture("portfolio-allocation-block-05-output-01", {
port_spec

})

## ---- portfolio-allocation-block-06 ----
res_current_block <- "portfolio-allocation-block-06"
port_spec <- add.constraint(portfolio = port_spec, type = "box",
                            min = 0, max = 1)
res_capture("portfolio-allocation-block-06-output-01", {
port_spec

})

## ---- portfolio-allocation-block-07 ----
res_current_block <- "portfolio-allocation-block-07"
port_spec <- add.objective(portfolio = port_spec,
                           type = "risk",
                           name = "StdDev")
port_spec <- add.objective(portfolio = port_spec,
                           type = "return",
                           name = "mean")
res_capture("portfolio-allocation-block-07-output-03", {
port_spec

})

## ---- portfolio-allocation-block-08 ----
res_current_block <- "portfolio-allocation-block-08"
set.seed(13)
opt_rand <- optimize.portfolio(fang, portfolio = port_spec,
                               optimize_method = "random", trace = TRUE)
opt_roi <- optimize.portfolio(fang, portfolio = port_spec,
                              optimize_method = "ROI", trace = TRUE)
res_capture("portfolio-allocation-block-08-output-05", {
opt_rand

})
res_capture("portfolio-allocation-block-08-output-06", {
opt_roi

})

## ---- portfolio-allocation-block-09 ----
res_current_block <- "portfolio-allocation-block-09"
FANG_monthly_returns <- FANG |>
    group_by(symbol) |>
    tq_transmute(select     = adjusted,
                 mutate_fun = periodReturn,
                 period     = "monthly",
                 type       = "arithmetic")
FANG_stats <- FANG_monthly_returns |>
summarise(mean = mean(monthly.returns),
          sd = sd(monthly.returns),
          sr = mean/sd)
res_capture("portfolio-allocation-block-09-output-04", {
FANG_stats

})

## ---- monthly-mean-and-volatility ----
res_current_block <- "monthly-mean-and-volatility"
res_plot_begin("monthly-mean-and-volatility")
res_plot_observed <- withVisible({
ggplot(FANG_stats, aes(x = sd, y = mean, color = symbol)) +
  geom_point(size = 5) +
  geom_text(aes(label = paste0(symbol)),
  vjust = 2, color = "black", size = 3.5) +
  labs(x = "Monthly standard deviation", y = "Mean monthly return") +
  scale_y_continuous(limits = c(0.01, 0.06),
                     labels = scales::percent) +
  scale_x_continuous(labels = scales::percent) +
  theme_tq() +
  theme(legend.position = "none", legend.title = element_blank())

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("monthly-mean-and-volatility", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fang-random-search ----
res_current_block <- "fang-random-search"
res_plot_begin("fang-random-search")
res_plot_observed <- withVisible({
local({
  cloud <- extractStats(opt_rand)
  chart.RiskReward(opt_rand, risk.col = "StdDev", return.col = "mean",
    chart.assets = FALSE, ann = FALSE,
    xlim = range(c(cloud[, "StdDev"], FANG_stats$sd)),
    ylim = range(c(cloud[, "mean"], FANG_stats$mean)))
  abline(v = 0.05941703, lty = 2)
  abline(h = 0.02566966, lty = 2)
  points(FANG_stats$sd, FANG_stats$mean)
  text(FANG_stats$sd, FANG_stats$mean, labels = FANG_stats$symbol,
    pos = c(3, 4, 4, 2), cex = 0.8)
  title(xlab = "Monthly standard deviation (decimal)",
        ylab = "Mean monthly return (decimal)")
  legend("bottomright", legend = c("Random-search optimum", "Equal weights"),
    col = c("blue", "orange"), pch = 19, cex = 0.9)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fang-random-search", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fang-random-weights ----
res_current_block <- "fang-random-weights"
res_plot_begin("fang-random-weights")
res_plot_observed <- withVisible({
chart.Weights(opt_rand)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fang-random-weights", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-13 ----
res_current_block <- "portfolio-allocation-block-13"
res_capture("portfolio-allocation-block-13-output-00", {
extractWeights(opt_rand)

})

## ---- portfolio-allocation-block-14 ----
res_current_block <- "portfolio-allocation-block-14"
opt_rand_mean <- as.numeric(extractObjectiveMeasures(opt_rand)$mean)
opt_rand_sd <-
  as.numeric(extractObjectiveMeasures(opt_rand)$StdDev[1,1])
opt_rand_sr <- opt_rand_mean/opt_rand_sd
opt_rand_summary <-data.frame(mean = opt_rand_mean,
                              sd = opt_rand_sd, sr = opt_rand_sr)
row.names(opt_rand_summary) <- "opt_rand"
res_capture("portfolio-allocation-block-14-output-07", {
FANG_stats |>
  add_row(symbol = "opt_rand", opt_rand_summary) |>
  arrange(-sr)

})

## ---- fang-optimizer ----
res_current_block <- "fang-optimizer"
res_plot_begin("fang-optimizer")
res_plot_observed <- withVisible({
# Reuse the recorded candidate cloud; plotting must not draw new portfolios.
fang_candidates <- extractStats(opt_rand)
plot(fang_candidates[, "StdDev"], fang_candidates[, "mean"],
     xlim = c(0.05, 0.18), col = "darkgray",
     xlab = "Monthly standard deviation (decimal)",
     ylab = "Mean monthly return (decimal)")
points(FANG_stats$sd, FANG_stats$mean)
text(FANG_stats$sd, FANG_stats$mean, labels = FANG_stats$symbol,
     pos = 4, cex = 0.8)
roi_coordinates <- extractObjectiveMeasures(opt_roi)
points(as.numeric(roi_coordinates$StdDev), as.numeric(roi_coordinates$mean),
       col = "blue", pch = 19)
points(opt_rand_sd, opt_rand_mean, pch = 19, cex = 1.5, col = "black")
legend("bottomright", legend = c("ROI optimum", "Random-search optimum"),
       col = c("blue", "black"), pch = 19, cex = 0.9)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fang-optimizer", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fang-optimizer-weights ----
res_current_block <- "fang-optimizer-weights"
res_plot_begin("fang-optimizer-weights")
res_plot_observed <- withVisible({
chart.Weights(opt_roi)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fang-optimizer-weights", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-17 ----
res_current_block <- "portfolio-allocation-block-17"
res_capture("portfolio-allocation-block-17-output-00", {
extractWeights(opt_roi)

})

## ---- portfolio-allocation-block-18 ----
res_current_block <- "portfolio-allocation-block-18"
opt_roi_mean <- as.numeric(extractObjectiveMeasures(opt_roi)$mean)
opt_roi_sd <-
  as.numeric(extractObjectiveMeasures(opt_roi)$StdDev)
opt_roi_sr <- opt_roi_mean/opt_roi_sd
opt_roi_summary <-data.frame(mean = opt_roi_mean,
                              sd = opt_roi_sd, sr = opt_roi_sr)
row.names(opt_roi_summary) <- "opt_roi"
res_capture("portfolio-allocation-block-18-output-07", {
FANG_stats |>
  add_row(symbol = "opt_rand", opt_rand_summary) |>
  add_row(symbol = "opt_roi", opt_roi_summary) |>
  arrange(-sr)

})

## ---- portfolio-allocation-block-19 ----
res_current_block <- "portfolio-allocation-block-19"
port_naive <- portfolio.spec(colnames(fang))
port_naive <- add.constraint(portfolio = port_naive,
                             type = "full_investment")
port_naive <- add.constraint(portfolio = port_naive,
                             type = "long_only")
port_naive <- add.objective(portfolio = port_naive,
                           type = "risk",
                           name = "StdDev")
port_naive <- add.objective(portfolio = port_naive,
                           type = "return",
                           name = "mean")

## ---- portfolio-allocation-block-20 ----
res_current_block <- "portfolio-allocation-block-20"
opt_naive <- equal.weight(fang, portfolio = port_naive)
opt_naive_mean <- as.numeric(extractObjectiveMeasures(opt_naive)$mean)
opt_naive_sd <-
  as.numeric(extractObjectiveMeasures(opt_naive)$StdDev)
opt_naive_sr <- opt_naive_mean/opt_naive_sd
opt_naive_summary <-data.frame(mean = opt_naive_mean,
                              sd = opt_naive_sd, sr = opt_naive_sr)
row.names(opt_naive_summary) <- "opt_naive"
res_capture("portfolio-allocation-block-20-output-07", {
FANG_stats |>
  add_row(symbol = "opt_rand", opt_rand_summary) |>
  add_row(symbol = "opt_roi", opt_roi_summary) |>
  add_row(symbol = "opt_naive", opt_naive_summary) |>
  arrange(-sr)

})

## ---- portfolio-allocation-block-21 ----
res_current_block <- "portfolio-allocation-block-21"
port_spec2 <- add.constraint(portfolio = port_spec, type = "return",
                             return_target = 0.03414333)
set.seed(13)
opt_roi2 <- optimize.portfolio(fang, portfolio = port_spec2,
                               optimize_method = "ROI", maxSR = TRUE,
                               rf = 0, trace = TRUE)

## ---- fang-max-sharpe-weights ----
res_current_block <- "fang-max-sharpe-weights"
res_plot_begin("fang-max-sharpe-weights")
res_plot_observed <- withVisible({
chart.Weights(opt_roi2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fang-max-sharpe-weights", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-23 ----
res_current_block <- "portfolio-allocation-block-23"
res_capture("portfolio-allocation-block-23-output-00", {
extractWeights(opt_roi2)

})

## ---- fang-max-sharpe ----
res_current_block <- "fang-max-sharpe"
res_plot_begin("fang-max-sharpe")
res_plot_observed <- withVisible({
chart.RiskReward(opt_roi2, risk.col = "StdDev",
xlim = c(0.07, 0.073),
ylim = c(0.032, 0.036),
return.col = "mean", chart.assets = TRUE, cex = 2, ann = FALSE)
title(xlab = "Monthly standard deviation (decimal)",
      ylab = "Mean monthly return (decimal)")
points(opt_naive_sd, opt_naive_mean, pch = 19, col = "orange", cex = 2)
legend("bottomright", legend = c("ROI maximum Sharpe", "Equal weights"),
col = c("blue", "orange"), pch = 19, cex = 0.8)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fang-max-sharpe", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-25 ----
res_current_block <- "portfolio-allocation-block-25"
opt_roi2_mean <- as.numeric(extractObjectiveMeasures(opt_roi2)$mean)
opt_roi2_sd <-
  as.numeric(extractObjectiveMeasures(opt_roi2)$StdDev)
opt_roi2_sr <- opt_roi2_mean/opt_roi2_sd
opt_roi2_summary <-data.frame(mean = opt_roi2_mean,
                              sd = opt_roi2_sd, sr = opt_roi2_sr)
row.names(opt_roi2_summary) <- "opt_roi2"
res_capture("portfolio-allocation-block-25-output-06", {
FANG_stats |>
  add_row(symbol = "opt_rand", opt_rand_summary) |>
  add_row(symbol = "opt_roi", opt_roi_summary) |>
  add_row(symbol = "opt_naive", opt_naive_summary) |>
  add_row(symbol = "opt_roi2", opt_roi2_summary) |>
  arrange(-sr)

})

## ---- portfolio-allocation-block-26 ----
res_current_block <- "portfolio-allocation-block-26"
sim = 1000
set.seed (7)
s_AMZN <- rnorm(sim, 0.02566966, 0.08172605)
s_FB <- rnorm(sim, 0.03412852, 0.09894324)
s_GOOG <- rnorm(sim, 0.01757620, 0.05941703)
s_NFLX <- rnorm(sim, 0.05919893, 0.16656346)
s_ran <- rnorm(sim, opt_rand$opt_values$mean, opt_rand$opt_values$StdDev)
s_roi <- rnorm(sim, opt_roi$opt_values$mean, opt_roi$opt_values$StdDev)

## ---- fang-return-simulations ----
res_current_block <- "fang-return-simulations"
res_plot_begin("fang-return-simulations")
res_plot_observed <- withVisible({
b = cbind(s_FB, s_AMZN, s_NFLX, s_GOOG, s_ran, s_roi)
boxplot(b, las = 2, names = c("META", "AMZN", "NFLX", "GOOG", "Random", "ROI"),
        ylab = "One-month return (decimal)")
abline(h = 0, lty = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fang-return-simulations", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-28 ----
res_current_block <- "portfolio-allocation-block-28"
r_stocks <- c(META = 0.1208283,
              AMZN = 0.101782,
              NFLX = 0.1076947,
              GOOG = 0.02058163)
res_capture("portfolio-allocation-block-28-output-03", {
r_stocks

})

## ---- portfolio-allocation-block-29 ----
res_current_block <- "portfolio-allocation-block-29"
realized_ret <- c(opt_rand = sum(opt_rand$weights * r_stocks),
                  opt_roi = sum(opt_roi$weights * r_stocks))
expected_ret <- c(opt_rand = opt_rand$opt_values$mean,
                  opt_roi = opt_roi$opt_values$mean)
res_capture("portfolio-allocation-block-29-output-05", {
data.frame(cbind(realized_ret, expected_ret))

})

## ---- fang-returns-and-realization ----
res_current_block <- "fang-returns-and-realization"
res_plot_begin("fang-returns-and-realization")
res_plot_observed <- withVisible({
boxplot(b, las = 2, names = c("META", "AMZN", "NFLX", "GOOG", "Random", "ROI"),
        ylab = "One-month return (decimal)")
abline(h = 0, lty = 2)
points(1, 0.1208283,  col = "red", pch = 19, cex = 2)
points(2, 0.101782,   col = "red", pch = 19, cex = 2)
points(3, 0.1076947,  col = "red", pch = 19, cex = 2)
points(4, 0.02058163, col = "red", pch = 19, cex = 2)
points(5, sum(opt_rand$weights * r_stocks), col = "red",
       pch = 19, cex = 2)
points(6, sum(opt_roi$weights * r_stocks),  col = "red",
       pch = 19, cex = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fang-returns-and-realization", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-31 ----
res_current_block <- "portfolio-allocation-block-31"
R_stocks <- c("NEM", "AMCR", "CLX", "VTR", "KR", "TXN", "F", "TXT",
              "KLAC", "VOD") |>
  tq_get(get = "stock.prices", from = "2010-01-01",
         to = "2015-12-31") |>
  group_by(symbol) |>
  tq_transmute(select     = adjusted,
               mutate_fun = periodReturn,
               period     = "monthly",
               col_rename = "R_stocks")
res_capture("portfolio-allocation-block-31-output-02", {
R_stocks

})

## ---- portfolio-allocation-block-32 ----
res_current_block <- "portfolio-allocation-block-32"
# Complete shared months match the comparison calendar, using this chapter's archive.
allocation_start <- as.Date("2012-06-01")
allocation_end <- as.Date("2015-11-30")
capm_stocks <- R_stocks |>
  filter(date >= allocation_start, date <= allocation_end) |>
  tbl_xts(spread_by = "symbol")
stopifnot(nrow(capm_stocks) == 42L, all(is.finite(capm_stocks)))
port_spec <- portfolio.spec(colnames(capm_stocks))
port_spec <- add.constraint(portfolio = port_spec, type = "weight_sum",
                            min_sum = 0.99, max_sum = 1.01)
port_spec <- add.constraint(portfolio = port_spec, type = "box",
                            min = 0, max = 1)
port_spec <- add.objective(portfolio = port_spec,
                           type = "risk",
                           name = "StdDev")
port_spec <- add.objective(portfolio = port_spec,
                           type = "return",
                           name = "mean")
res_capture("portfolio-allocation-block-32-output-07", {
port_spec

})

## ---- ten-stock-random-search ----
res_current_block <- "ten-stock-random-search"
res_plot_begin("ten-stock-random-search")
res_plot_observed <- withVisible({
set.seed(13)
opt_rand <- optimize.portfolio(capm_stocks, portfolio = port_spec,
                          optimize_method = "random", trace = TRUE)
local({
  cloud <- extractStats(opt_rand)
  optimum <- opt_rand$objective_measures
  allocations <- data.frame(
    label = c("Random-search optimum", "Equal weights"),
    risk = c(optimum$StdDev, cloud[1, "StdDev"]),
    return = c(optimum$mean, cloud[1, "mean"]),
    colour = c("#2166AC", "#C27021")
  )
  allocation_candidate_plot(
    opt_rand, allocations,
    label_x = c(NEM = -0.004, AMCR = -0.004, CLX = -0.010, VTR = 0.007,
                KR = 0.004, TXN = 0.004, F = -0.006, TXT = 0.005,
                KLAC = 0.004, VOD = 0.007),
    label_y = c(NEM = 0.002, AMCR = -0.003, CLX = -0.005, VTR = -0.001,
                KR = -0.003, TXN = 0.004, F = -0.004, TXT = 0.003,
                KLAC = 0.003, VOD = -0.005),
    guide_slope = drop(optimum$mean / optimum$StdDev)
  ) + ggplot2::theme(plot.margin = ggplot2::margin(6, 18, 5, 6))
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("ten-stock-random-search", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-34 ----
res_current_block <- "portfolio-allocation-block-34"
res_capture("portfolio-allocation-block-34-output-00", {
extractWeights(opt_rand)

})

## ---- ten-stock-random-weights ----
res_current_block <- "ten-stock-random-weights"
res_plot_begin("ten-stock-random-weights")
res_plot_observed <- withVisible({
chart.Weights(opt_rand)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("ten-stock-random-weights", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- ten-stock-optimizer ----
res_current_block <- "ten-stock-optimizer"
res_plot_begin("ten-stock-optimizer")
res_plot_observed <- withVisible({
opt_roi <- optimize.portfolio(capm_stocks, portfolio = port_spec,
                          optimize_method = "ROI", trace = TRUE)
local({
  risk <- apply(opt_roi$R, 2, sd)
  average <- colMeans(opt_roi$R)
  chart.RiskReward(opt_roi, risk.col = "StdDev", return.col = "mean",
                   rp = TRUE, chart.assets = FALSE, ann = FALSE,
                   xlim = c(0.025, max(risk) * 1.04),
                   ylim = extendrange(average, f = 0.04))
  abline(0, opt_roi$objective_measures$mean /
           opt_roi$objective_measures$StdDev, lwd = 2, col = "red")
  points(risk, average)
  label_side <- c(NEM = 2, AMCR = 2, CLX = 2, VTR = 4, KR = 2,
                  TXN = 3, F = 2, TXT = 4, KLAC = 4, VOD = 4)
  text(risk, average, names(risk), pos = label_side[names(risk)], cex = 0.8)
  title(xlab = "Monthly standard deviation (decimal)",
        ylab = "Mean monthly return (decimal)")
  legend("bottomleft", legend = "ROI optimum", col = "blue",
         pch = 19, cex = 0.85, bty = "n")
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("ten-stock-optimizer", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-37 ----
res_current_block <- "portfolio-allocation-block-37"
res_capture("portfolio-allocation-block-37-output-00", {
extractWeights(opt_roi)

})

## ---- ten-stock-optimizer-weights ----
res_current_block <- "ten-stock-optimizer-weights"
res_plot_begin("ten-stock-optimizer-weights")
res_plot_observed <- withVisible({
chart.Weights(opt_roi)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("ten-stock-optimizer-weights", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-39 ----
res_current_block <- "portfolio-allocation-block-39"
set.seed(13)
data = mvrnorm(n = 48, mu = c(0.2, 0.5),
               Sigma = matrix(c(1, -1.4, -1.4, 2), nrow = 2),
               empirical = TRUE)/10
xy = as.data.frame(data)
X = xy$V1
Y = xy$V2
fang_xy <- fang
fang_xy$X <- X
fang_xy$Y <- Y
res_capture("portfolio-allocation-block-39-output-09", {
head(fang_xy)

})

## ---- portfolio-allocation-block-40 ----
res_current_block <- "portfolio-allocation-block-40"
res_capture("portfolio-allocation-block-40-output-00", {
cor(fang_xy)

})

## ---- portfolio-allocation-block-41 ----
res_current_block <- "portfolio-allocation-block-41"
w_x <- seq(0, 1, 0.01)
w_y <- 1 - w_x

## ---- portfolio-allocation-block-42 ----
res_current_block <- "portfolio-allocation-block-42"
ret_xy <- w_x * mean(fang_xy$X) + w_y * mean(fang_xy$Y)
sd_xy <- (w_x^2 * sd(fang_xy$X)^2 +
          w_y^2 * sd(fang_xy$Y)^2 +
          2 * w_x * w_y * sd(fang_xy$X) * sd(fang_xy$Y) *
            cor(fang_xy$X, fang_xy$Y))^0.5

## ---- two-asset-frontier ----
res_current_block <- "two-asset-frontier"
res_plot_begin("two-asset-frontier")
res_plot_observed <- withVisible({
plot(sd_xy, ret_xy, type = "l", col = "grey60",
     xlim = c(0, 0.15), ylim = c(0, 0.05),
     xlab = "Monthly standard deviation (decimal)",
     ylab = "Mean monthly return (decimal)")
lines(sd_xy[w_x <= (var(Y)-cov(X,Y))/(var(X)+var(Y)-2*cov(X,Y))],
      ret_xy[w_x <= (var(Y)-cov(X,Y))/(var(X)+var(Y)-2*cov(X,Y))],
      col = "#0072B2", lwd = 2)
abline(v = 0, lty = 2)
abline(h = 0, lty = 2)
points(sd(fang_xy$X), mean(fang_xy$X), cex = 2, pch = 19, col = "red")
points(sd(fang_xy$Y), mean(fang_xy$Y), cex = 2, pch = 19, col = "blue")
legend("bottomright", legend = c("X", "Y", "Efficient branch", "Opportunity set"),
       col = c("red", "blue", "#0072B2", "grey60"),
       pch = c(19, 19, NA, NA), lty = c(NA, NA, 1, 1),
       lwd = c(NA, NA, 2, 1), cex = 0.75, bty = "n")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("two-asset-frontier", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-44 ----
res_current_block <- "portfolio-allocation-block-44"
res_capture("portfolio-allocation-block-44-output-00", {
min(sd_xy)

})

## ---- portfolio-allocation-block-45 ----
res_current_block <- "portfolio-allocation-block-45"
res_capture("portfolio-allocation-block-45-output-00", {
which.min(sd_xy)

})

## ---- two-asset-minimum-variance ----
res_current_block <- "two-asset-minimum-variance"
res_plot_begin("two-asset-minimum-variance")
res_plot_observed <- withVisible({
plot(sd_xy, ret_xy, type = "l", col = "grey60",
     xlim = c(0, 0.15), ylim = c(0, 0.05),
     xlab = "Monthly standard deviation (decimal)",
     ylab = "Mean monthly return (decimal)")
lines(sd_xy[w_x <= (var(Y)-cov(X,Y))/(var(X)+var(Y)-2*cov(X,Y))],
      ret_xy[w_x <= (var(Y)-cov(X,Y))/(var(X)+var(Y)-2*cov(X,Y))],
      col = "#0072B2", lwd = 2)
abline(v = 0, lty = 2)
abline(h = 0, lty = 2)
points(sd(fang_xy$X), mean(fang_xy$X), cex = 2, pch = 19, col = "red")
points(sd(fang_xy$Y), mean(fang_xy$Y), cex = 2, pch = 19, col = "blue")
points(sd_xy[60], ret_xy[60], cex = 1.5, pch = 19)
text(sd_xy[60], ret_xy[60], labels = "Grid minimum", pos = 4, cex = 0.75)
legend("bottomright", legend = c("X", "Y", "Efficient branch", "Opportunity set"),
       col = c("red", "blue", "#0072B2", "grey60"),
       pch = c(19, 19, NA, NA), lty = c(NA, NA, 1, 1),
       lwd = c(NA, NA, 2, 1), cex = 0.75, bty = "n")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("two-asset-minimum-variance", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-47 ----
res_current_block <- "portfolio-allocation-block-47"
res_capture("portfolio-allocation-block-47-output-00", {
w_x[60]

})
res_capture("portfolio-allocation-block-47-output-01", {
w_y[60]

})

## ---- portfolio-allocation-block-48 ----
res_current_block <- "portfolio-allocation-block-48"
port_spec <- portfolio.spec(colnames(fang_xy))
port_spec <- add.constraint(portfolio =
                              port_spec, type = "full_investment")
port_spec <- add.constraint(portfolio = port_spec, type = "long_only")
port_spec <- add.objective(portfolio = port_spec,
                           type = "risk",
                           name = "StdDev")
port_spec <- add.objective(portfolio = port_spec,
                           type = "return",
                           name = "mean")
set.seed(13)
opt_xy <- optimize.portfolio(fang_xy, portfolio = port_spec,
                          optimize_method = "random", trace = TRUE)

## ---- random-portfolio-and-fang ----
res_current_block <- "random-portfolio-and-fang"
res_plot_begin("random-portfolio-and-fang")
res_plot_observed <- withVisible({
local({
  cloud <- extractStats(opt_xy)
  optimum <- opt_xy$objective_measures
  allocations <- data.frame(
    label = c("FANG + X/Y search optimum", "FANG + X/Y equal weights",
              "FANG search optimum", "FANG ROI optimum", "FANG equal weights"),
    risk = c(optimum$StdDev, cloud[1, "StdDev"],
             opt_rand_sd, opt_roi_sd, opt_naive_sd),
    return = c(optimum$mean, cloud[1, "mean"],
               opt_rand_mean, opt_roi_mean, opt_naive_mean),
    colour = c("#2166AC", "#C27021", "#233443", "#B32138", "#72478C")
  )
  allocation_candidate_plot(
    opt_xy, allocations,
    label_x = c(META = 0.005, AMZN = 0.005, NFLX = -0.006,
                GOOG = -0.006, X = 0.005, Y = -0.005),
    label_y = c(META = 0.002, AMZN = -0.004, NFLX = -0.004,
                GOOG = -0.004, X = -0.003, Y = 0.004)
  ) + ggplot2::guides(colour = ggplot2::guide_legend(ncol = 2, byrow = TRUE))
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("random-portfolio-and-fang", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-50 ----
res_current_block <- "portfolio-allocation-block-50"
res_capture("portfolio-allocation-block-50-output-01", {
extractWeights(opt_xy)

})
opt_xy_mean <- as.numeric(extractObjectiveMeasures(opt_xy)$mean)
opt_xy_sd <-
  as.numeric(extractObjectiveMeasures(opt_xy)$StdDev)
opt_xy_sr <- opt_xy_mean/opt_xy_sd
opt_xy_summary <-data.frame(mean = opt_xy_mean,
                              sd = opt_xy_sd, sr = opt_xy_sr)
row.names(opt_xy_summary) <- "opt_xy"
res_capture("portfolio-allocation-block-50-output-10", {
FANG_stats |>
  add_row(symbol = "opt_rand", opt_rand_summary) |>
  add_row(symbol = "opt_roi", opt_roi_summary) |>
  add_row(symbol = "opt_naive", opt_naive_summary) |>
  add_row(symbol = "opt_roi2", opt_roi2_summary) |>
  add_row(symbol = "opt_xy", opt_xy_summary) |>
  arrange(-sr)

})

## ---- portfolio-allocation-block-51 ----
res_current_block <- "portfolio-allocation-block-51"
data(indexes, envir=environment())
returns <- indexes[, 1:4]
res_capture("portfolio-allocation-block-51-output-03", {
tail(returns)

})

## ---- portfolio-allocation-block-52 ----
res_current_block <- "portfolio-allocation-block-52"
n <- ncol(returns)
equal_weights <- rep(1 / n, n)
benchmark_returns <- Return.portfolio(R = returns,
                                      weights = equal_weights,
                                      rebalance_on = "quarters")
colnames(benchmark_returns) <- "benchmark"
benchmark_returns_full <- benchmark_returns
benchmark_returns <- benchmark_returns["1985/"]
res_capture("portfolio-allocation-block-52-output-06", {
allocation_performance(benchmark_returns)

})

## ---- portfolio-allocation-block-53 ----
res_current_block <- "portfolio-allocation-block-53"
base_port_spec <- portfolio.spec(assets = colnames(returns))
base_port_spec <- add.constraint(portfolio = base_port_spec,
                                 type = "weight_sum",
                                 min_sum = 0.99, max_sum = 1.01)
base_port_spec <- add.constraint(portfolio = base_port_spec,
                                 type = "box", min = 0, max = 1)
base_port_spec <- add.objective(portfolio = base_port_spec,
                                type = "risk", name = "StdDev")

## ---- portfolio-allocation-block-54 ----
res_current_block <- "portfolio-allocation-block-54"
base_weights <- quarterly_min_sd_weights(returns, base_port_spec)
base_returns <- Return.portfolio(returns, base_weights)
colnames(base_returns) <- "base"
base_returns_full <- base_returns
base_returns <- base_returns["1985/"]

## ---- quarterly-weights ----
res_current_block <- "quarterly-weights"
res_plot_begin("quarterly-weights")
res_plot_observed <- withVisible({
chart.StackedBar(w = base_weights, main = "Weights")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("quarterly-weights", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-56 ----
res_current_block <- "portfolio-allocation-block-56"
ret <- cbind(benchmark_returns, base_returns)
base_performance <- allocation_performance(ret)
res_capture("portfolio-allocation-block-56-output-03", {
base_performance

})

## ---- portfolio-allocation-block-57 ----
res_current_block <- "portfolio-allocation-block-57"
box_port_spec <- base_port_spec
# Replace constraint 2 (the existing box constraint), not asset 2.
box_port_spec <- add.constraint(portfolio = box_port_spec,
                                type = "box", min = 0.05, max = 0.4,
                                indexnum = 2)
box_weights <- quarterly_min_sd_weights(returns, box_port_spec)
box_returns <- Return.portfolio(returns, box_weights)
colnames(box_returns) <- "box"
box_returns_full <- box_returns
box_returns <- box_returns["1985/"]

## ---- constrained-weights ----
res_current_block <- "constrained-weights"
res_plot_begin("constrained-weights")
res_plot_observed <- withVisible({
chart.StackedBar(w = box_weights, main = "Weights")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("constrained-weights", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-block-59 ----
res_current_block <- "portfolio-allocation-block-59"
ret <- cbind(ret, box_returns)
primary_drawdowns <- maxDrawdown(ret)
allocation_comparison <- allocation_performance(ret)
res_capture("portfolio-allocation-block-59-output-03", {
allocation_comparison

})

## ---- asset-class-wealth ----
res_current_block <- "asset-class-wealth"
res_plot_begin("asset-class-wealth")
res_plot_observed <- withVisible({
charts.PerformanceSummary(R = ret)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("asset-class-wealth", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-horizon-dispersion ----
res_current_block <- "portfolio-allocation-horizon-dispersion"
res_plot_begin("portfolio-allocation-horizon-dispersion")
res_plot_observed <- withVisible({
years <- 1:16
annual_log_sd <- 0.20
growth_summary <- c("Cumulative log growth", "Average annual log growth")
investment_horizon_dispersion <- data.frame(
  years = rep(years, 2),
  growth = factor(rep(growth_summary, each = length(years)),
                  levels = growth_summary),
  sd_log_pp = 100 * c(annual_log_sd * sqrt(years),
                      annual_log_sd / sqrt(years))
)
ggplot(investment_horizon_dispersion,
       aes(x = years, y = sd_log_pp, colour = growth)) +
  geom_line(linewidth = 0.8) +
  geom_point(data = subset(investment_horizon_dispersion,
                           years %in% c(1, 4, 9, 16)), size = 1.7) +
  facet_wrap(~ growth, scales = "free_y") +
  scale_x_continuous(breaks = c(1, 4, 9, 16)) +
  scale_colour_manual(values = c("#2E647A", "#A54B22"), guide = "none") +
  labs(x = "Investment horizon (years)",
       y = "Standard deviation (log percentage points)") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), panel.spacing.x = grid::unit(1, "lines"))
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("portfolio-allocation-horizon-dispersion",
                                 res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-full-history-comparison ----
res_current_block <- "portfolio-allocation-full-history-comparison"
ret_full <- cbind(benchmark_returns_full, base_returns_full, box_returns_full)
full_history_performance <- allocation_performance(ret_full)
full_history_drawdowns <- maxDrawdown(ret_full)
res_capture("portfolio-allocation-full-history-comparison-output-00", {
full_history_performance
})
post_training_returns <- returns["1985/"]
trade_volume_summary <- bind_rows(
  portfolio_trade_volume(post_training_returns, equal_weights,
                         "Benchmark", rebalance_on = "quarters"),
  portfolio_trade_volume(post_training_returns, base_weights, "Base"),
  portfolio_trade_volume(post_training_returns, box_weights, "Box")
)
res_capture("portfolio-allocation-trade-volume-output-00", {
trade_volume_summary
})

## ---- portfolio-allocation-full-history ----
res_current_block <- "portfolio-allocation-full-history"
res_plot_begin("portfolio-allocation-full-history")
res_plot_observed <- withVisible({
charts.PerformanceSummary(R = ret_full)
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("portfolio-allocation-full-history", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- portfolio-allocation-modern ----
source(file.path(res_module_dir, "..", "value-at-risk", "market-panel.R"), local = TRUE)
source(file.path(res_module_dir, "modern.R"), local = TRUE)
modern_allocation_results <- modern_allocation(
  read_market_panel(file.path(res_module_dir, "..", "value-at-risk", "data"))
)
modern_allocation_summary <- modern_allocation_results$summary
modern_allocation_witness <- modern_allocation_results$witness
res_result_names <- c(res_result_names, "modern_allocation_summary", "modern_allocation_witness")
