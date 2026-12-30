## ---- value-at-risk-block-01 ----
res_current_block <- "value-at-risk-block-01"
df <- read.table(file.path(res_module_dir,"data","dataR.txt"), sep = "", header = TRUE)

## ---- value-at-risk-block-02 ----
res_current_block <- "value-at-risk-block-02"
res_capture("value-at-risk-block-02-output-00", {
head(df)

})

## ---- value-at-risk-block-03 ----
res_current_block <- "value-at-risk-block-03"
df.Adj <- df |>
  mutate(Day = c(0:501)) |>
  mutate(AFTSE100 = FTSE100 * USDGBP) |>
  mutate(ACAC40 = CAC40 / EURUSD) |>
  mutate(ANikkei = Nikkei / YENUSD)

## ---- value-at-risk-block-04 ----
res_current_block <- "value-at-risk-block-04"
res_capture("value-at-risk-block-04-output-00", {
df.Adj |>
  select(Day, DJIA, AFTSE100, ACAC40, ANikkei) |>
  slice(1, 2, 3, 4, 500, 501)

})

## ---- usd-index-levels ----
res_current_block <- "usd-index-levels"
res_plot_begin("usd-index-levels")
res_plot_observed <- withVisible({
df.Adj |>
  mutate(ANikkei = ANikkei*100) |>
  mutate(obs = c(1:502)) |>
  select(obs, DJIA, AFTSE100, ACAC40, ANikkei) |>
  filter(obs < 502) |>
  gather(IX, Adj, DJIA, AFTSE100, ACAC40, ANikkei) |>
  mutate(IX = as.factor(IX)) |>
  ggplot(aes(x = obs, y = Adj, col = IX)) +
  geom_line(linewidth = 0.65) +
  scale_colour_manual(
    breaks = c("DJIA", "AFTSE100", "ACAC40", "ANikkei"),
    values = setNames(var_index_colours, c("DJIA", "AFTSE100", "ACAC40", "ANikkei")),
    labels = var_index_names
  ) +
  labs(y = "USD-equivalent index level", x = "Trading-day observation",
       colour = NULL) +
  judgment_figure_theme()

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("usd-index-levels", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- usd-index-levels-zoom ----
res_current_block <- "usd-index-levels-zoom"
res_plot_begin("usd-index-levels-zoom")
res_plot_observed <- withVisible({
tomorrow <- df.Adj |>
  mutate(ANikkei = ANikkei*100) |>
  mutate(obs = c(1:502)) |>
  select(obs, DJIA, AFTSE100, ACAC40, ANikkei) |>
  filter(obs == 502) |>
  gather(IX, Adj, DJIA, AFTSE100, ACAC40, ANikkei) |>
  mutate(IX = as.factor(IX))
df.Adj |>
  mutate(ANikkei = ANikkei*100) |>
  mutate(obs = c(1:502)) |>
  select(obs, DJIA, AFTSE100, ACAC40, ANikkei) |>
  filter(obs > 400) |>
  filter(obs < 502) |>
  gather(IX, Adj, DJIA, AFTSE100, ACAC40, ANikkei) |>
  mutate(IX = as.factor(IX)) |>
  ggplot(aes(x = obs, y = Adj, col = IX)) +
  geom_line(linewidth = 0.65) +
  geom_point(data = tomorrow, shape = 21, fill = "white",
             size = 2.8, stroke = 0.9, show.legend = FALSE) +
  scale_colour_manual(
    breaks = c("DJIA", "AFTSE100", "ACAC40", "ANikkei"),
    values = setNames(var_index_colours, c("DJIA", "AFTSE100", "ACAC40", "ANikkei")),
    labels = var_index_names
  ) +
  labs(y = "USD-equivalent index level", x = "Trading-day observation",
       colour = NULL) +
  judgment_figure_theme()

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("usd-index-levels-zoom", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- value-at-risk-block-07 ----
res_current_block <- "value-at-risk-block-07"
res_capture("value-at-risk-block-07-output-00", {
tomorrow

})

## ---- value-at-risk-block-08 ----
res_current_block <- "value-at-risk-block-08"
res_capture("value-at-risk-block-08-output-00", {
df.Adj |>
  select(Day, DJIA, AFTSE100, ACAC40, ANikkei) |>
  slice(1, 2, 3, 4, 500, 501)

})

## ---- value-at-risk-block-09 ----
res_current_block <- "value-at-risk-block-09"
df.Adj.S <- df.Adj |>
  mutate(obs = c(0:501)) |>
  mutate(SDJIA = DJIA[501] * (DJIA/lag(DJIA))) |>
  mutate(SFTSE100 = AFTSE100[501] * (AFTSE100/lag(AFTSE100))) |>
  mutate(SCAC40 = ACAC40[501] * (ACAC40/lag(ACAC40))) |>
  mutate(SNikkei = ANikkei[501] * (ANikkei/lag(ANikkei)))
res_capture("value-at-risk-block-09-output-02", {
df.Adj.S |>
  select(obs, SDJIA, SFTSE100, SCAC40, SNikkei) |>
  slice(2, 3, 4, 500, 501)

})

## ---- value-at-risk-block-10 ----
res_current_block <- "value-at-risk-block-10"
levels(tomorrow$IX) <- list(SCAC40 = "ACAC40", SDJIA = "DJIA",
                         SFTSE100 = "AFTSE100", SNikkei = "ANikkei")
res_capture("index-levels-by-observation", {
df.Adj.S |>
  mutate(SNikkei = SNikkei*100) |>
  mutate(obs = c(1:502)) |>
  select(obs, SDJIA, SFTSE100, SCAC40, SNikkei) |>
  filter(obs < 502) |>
  gather(IX, S, SDJIA, SFTSE100, SCAC40, SNikkei) |>
  mutate(IX = as.factor(IX)) |>
  ggplot(aes(x = IX, fill = IX)) +
  geom_violin(aes(IX, S), draw_quantiles = 0.5) +
  geom_point(aes(IX, Adj), size = 3,
             data = tomorrow, show.legend = FALSE) +
  scale_fill_manual(values = setNames(var_index_colours,
    c("SDJIA", "SFTSE100", "SCAC40", "SNikkei"))) +
  scale_x_discrete(labels = setNames(var_index_names,
    c("SDJIA", "SFTSE100", "SCAC40", "SNikkei"))) +
  labs(y = "USD-equivalent index level", x = "") +
  judgment_figure_theme(legend_position = "none")

})

## ---- value-at-risk-block-11 ----
res_current_block <- "value-at-risk-block-11"
df.Adj.S <- df.Adj.S |>
  mutate(p = (4000 * SDJIA / DJIA[501]) + # Investment portfolio value
             (3000 * SFTSE100 / AFTSE100[501]) +
             (1000 * SCAC40 / ACAC40[501]) +
             (2000 * SNikkei / ANikkei[501])) |>
  mutate(l = 10000 - p) # Losses l
res_capture("value-at-risk-block-11-output-02", {
df.Adj.S |>
  select(obs, SDJIA, SFTSE100, SCAC40, SNikkei, p, l) |>
  slice(2, 3, 4, 500, 501)

})

## ---- value-at-risk-block-12 ----
res_current_block <- "value-at-risk-block-12"
l <- df.Adj.S |>
  mutate(obs = c(0:501)) |>
  select(obs, l) |>
  filter(obs > 0 & obs < 501) |>
  select(l) |>
  unlist()
l.tomorrow <- df.Adj.S |>
  mutate(obs = c(0:501)) |>
  select(obs, l) |>
  filter(obs == 501) |>
  select(l) |>
  unlist()
VaR.hist.discrete <- sort(l, decreasing = TRUE)[5L]

## ---- scenario-losses ----
res_current_block <- "scenario-losses"
res_plot_begin("scenario-losses")
res_plot_observed <- withVisible({
local({
  old <- par(mar = c(4.5, 4.7, 4.7, 1))
  on.exit(par(old))
  plot(l, type = "h", lwd = 1.25,
       xlab = "500 scenarios (sorted by historical date)",
       ylab = "One-day loss (USD thousands)",
       col = ifelse(l < 0, var_loss_colours["Gain"], var_loss_colours["Loss"]))
  points(501, l.tomorrow, pch = 19, cex = 1.2)
  abline(0, 0, col = "grey45")
  abline(v = 0, col = "grey45")
  lines(seq(0, max(l, na.rm = TRUE), length.out = 500), lty = 2, col = "grey40")
  lines(seq(0, min(l, na.rm = TRUE), length.out = 500), lty = 2, col = "grey40")
  abline(h = VaR.hist.discrete, lwd = 1.5, col = "#217A60")
  var_loss_legend(
    c("Gains", "Losses", sprintf("Fifth-worst VaR: %.3f", VaR.hist.discrete),
      "Realized loss"),
    c(var_loss_colours, "#217A60", "black"), c(1, 1, 1, NA), c(NA, NA, NA, 19)
  )
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("scenario-losses", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- loss-histogram ----
res_current_block <- "loss-histogram"
res_plot_begin("loss-histogram")
res_plot_observed <- withVisible({
local({
  old <- par(mar = c(4.5, 4.7, 3.5, 1))
  on.exit(par(old))
  hist(l, 15, xlab = "One-day loss (USD thousands)", main = NULL)
  points(l.tomorrow, 1, pch = 19, cex = 1.15)
  abline(v = VaR.hist.discrete, col = "#217A60", lwd = 1.5)
  var_loss_legend(
    c(sprintf("Fifth-worst VaR: %.3f", VaR.hist.discrete), "Realized loss"),
    c("#217A60", "black"), c(1, NA), c(NA, 19)
  )
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("loss-histogram", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- loss-density ----
res_current_block <- "loss-density"
res_plot_begin("loss-density")
res_plot_observed <- withVisible({
densi <- density(l, na.rm = TRUE)
local({
  old <- par(mar = c(4.5, 4.7, 3.5, 1))
  on.exit(par(old))
  plot(densi, main = "", xlab = "One-day loss (USD thousands)",
       ylab = "Density per USD thousand")
  polygon(densi, col = "grey", border = "black")
  points(l.tomorrow, 0, pch = 19, cex = 1.15)
  abline(v = VaR.hist.discrete, col = "#217A60", lwd = 1.5)
  var_loss_legend(
    c(sprintf("Fifth-worst VaR: %.3f", VaR.hist.discrete), "Realized loss"),
    c("#217A60", "black"), c(1, NA), c(NA, 19)
  )
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("loss-density", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- historical-loss-tail ----
res_current_block <- "historical-loss-tail"
res_plot_begin("historical-loss-tail")
res_plot_observed <- withVisible({
hist(l, 15, axes = F, lty = "blank", col = "grey", main = "",
     xlab = "One-day loss (USD thousands)")
axis(1, pos = 0)
axis(2, pos = 0, las = 1)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("historical-loss-tail", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- value-at-risk-block-17 ----
res_current_block <- "value-at-risk-block-17"
Table22.4 <- data.frame(scenario.number = order(l, decreasing = TRUE),
                        `loss in positive values` =
                          l[order(l, decreasing = TRUE)])
res_capture("value-at-risk-block-17-output-01", {
head(Table22.4, 15)

})

## ---- value-at-risk-block-18 ----
res_current_block <- "value-at-risk-block-18"
res_capture("value-at-risk-block-18-output-00", {
tail(Table22.4)

})

## ---- value-at-risk-block-19 ----
res_current_block <- "value-at-risk-block-19"
VaR.hist <- round(unname(VaR.hist.discrete), 4)
Results <- data.frame(VaR.method = "Fifth-worst historical loss, original weights",
                      VaR = VaR.hist)
res_capture("value-at-risk-block-19-output-02", {
Results

})

## ---- largest-historical-losses ----
res_current_block <- "largest-historical-losses"
res_plot_begin("largest-historical-losses")
res_plot_observed <- withVisible({
local({
  ranks <- head(order(l, decreasing = TRUE), 19L)
  barplot(l[ranks], names.arg = ranks, ylim = c(0, 500),
          las = 2, cex.names = 0.9, ylab = "One-day loss (USD thousands)",
          col = var_loss_colours["Loss"], border = NA,
          xlab = "Historical scenario ID (ranked by loss)")
  abline(h = VaR.hist.discrete, lwd = 1.7)
  abline(h = 0, lwd = 1.5)
  abline(h = l.tomorrow, lwd = 1.7, col = "#217A60")
  legend("topright", legend = c(sprintf("Fifth-worst VaR: %.3f", VaR.hist.discrete),
         "Realized loss"), col = c("black", "#217A60"), bty = "n", lwd = 1.7)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("largest-historical-losses", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- value-at-risk-block-21 ----
res_current_block <- "value-at-risk-block-21"
VaR.hist.quantile <- quantile(l, 0.99, type = 7)
res_capture("value-at-risk-block-21-output-01", {
VaR.hist.quantile

})

## ---- value-at-risk-block-22 ----
res_current_block <- "value-at-risk-block-22"
res_capture("value-at-risk-block-22-output-01", {
VaR.hist.discrete

})

## ---- value-at-risk-block-23 ----
res_current_block <- "value-at-risk-block-23"
res_capture("value-at-risk-block-23-output-00", {
quantile(l, 0.99, type = 7)

})

## ---- value-at-risk-by-confidence ----
res_current_block <- "value-at-risk-by-confidence"
res_plot_begin("value-at-risk-by-confidence")
res_plot_observed <- withVisible({
plot(seq(from = 0.902, to = 1, by = 0.002),
     quantile(l, seq(from = 0.902, to = 1, by = 0.002), type = 7), cex = 1.5,
     xlab = "Confidence level (vertical line at 99%)",
     ylab = "Portfolio VaR (USD thousands)")
abline(v = 0.99, lty = 2, lwd = 2)
abline(h = VaR.hist.quantile, col = "blue", lty = 2, lwd = 2)
abline(h = VaR.hist.discrete, col = "red", lty = 2, lwd = 2)
legend("topleft", legend = c("99% level", sprintf("Fifth-worst VaR: %.3f", VaR.hist.discrete),
                             sprintf("Type-7 VaR: %.4f", VaR.hist.quantile)),
       col = c("black", "red", "blue"), lty = 2, bg = "white", lwd = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("value-at-risk-by-confidence", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- value-at-risk-block-25 ----
res_current_block <- "value-at-risk-block-25"
ci <- seq(0, 1, length.out = 500)
ind <- c(1:500)
res_capture("value-at-risk-block-25-output-02", {
tail(data.frame("Type-7 quantile" = quantile(l, ci, type = 7),
                "scenario number" = order(l),
                "sort losses" = sort(l)))

})

## ---- value-at-risk-block-26 ----
res_current_block <- "value-at-risk-block-26"
Results.updated <- Results |>
  add_row(VaR.method =
            "Interpolated type-7 historical VaR, original weights",
          VaR = VaR.hist.quantile) |>
  arrange(VaR.method)
res_capture("value-at-risk-block-26-output-01", {
Results.updated

})

## ---- value-at-risk-block-27 ----
res_current_block <- "value-at-risk-block-27"
R <- df.Adj |>
  select(Day, DJIA, AFTSE100, ACAC40, ANikkei) |>
  mutate(RDJIA = (DJIA-lag(DJIA))/lag(DJIA)) |>
  mutate(RFTSE100 = (AFTSE100-lag(AFTSE100))/lag(AFTSE100)) |>
  mutate(RCAC40 = (ACAC40-lag(ACAC40))/lag(ACAC40)) |>
  mutate(Nikkei = (ANikkei-lag(ANikkei))/lag(ANikkei)) |>
  select(RDJIA, RFTSE100, RCAC40, Nikkei) |>
  slice(-1)
R.tomorrow <- R |>
  slice(501)
R <- R |>
  slice(-501)

## ---- value-at-risk-block-28 ----
res_current_block <- "value-at-risk-block-28"
Rcor <- cor(R)
Table23.5 <- Rcor
res_capture("value-at-risk-block-28-output-02", {
Table23.5

})

## ---- value-at-risk-block-29 ----
res_current_block <- "value-at-risk-block-29"
Rcov <- cov(R)
Table23.6 <- Rcov
res_capture("value-at-risk-block-29-output-02", {
Table23.6

})

## ---- value-at-risk-block-30 ----
res_current_block <- "value-at-risk-block-30"
Rsd <- apply(R, 2, sd)
alpha <- c(4000, 3000, 1000, 2000)
res_capture("value-at-risk-block-30-output-02", {
(Pvar <- t(alpha) %*% Rcov %*% alpha) # equation in page 506 (chapter 22)

})

## ---- value-at-risk-block-31 ----
res_current_block <- "value-at-risk-block-31"
res_capture("value-at-risk-block-31-output-00", {
(Psd <- Pvar^0.5)

})

## ---- value-at-risk-block-32 ----
res_current_block <- "value-at-risk-block-32"
res_capture("value-at-risk-block-32-output-00", {
(VaR.ew <- qnorm(0.99, 0, 1) * Psd)

})

## ---- value-at-risk-block-33 ----
res_current_block <- "value-at-risk-block-33"
Results.updated <- Results.updated |>
  add_row(VaR.method =
            "Model building equal observation weights, original weights",
          VaR = VaR.ew) |>
  arrange(VaR.method)
res_capture("value-at-risk-block-33-output-01", {
Results.updated

})

## ---- value-at-risk-block-34 ----
res_current_block <- "value-at-risk-block-34"

## ---- value-at-risk-block-35 ----
res_current_block <- "value-at-risk-block-35"
Rdf <- as.data.frame(R)
C <- covEWMA(Rdf, lambda = 0.94)[500,,]
Table23.7 <- C
res_capture("value-at-risk-block-35-output-03", {
Table23.7

})

## ---- value-at-risk-block-36 ----
res_current_block <- "value-at-risk-block-36"
res_capture("value-at-risk-block-36-output-00", {
(Pvar_EWMA <- t(alpha) %*% C %*% alpha)

})

## ---- value-at-risk-block-37 ----
res_current_block <- "value-at-risk-block-37"
res_capture("value-at-risk-block-37-output-00", {
(Psd_EWMA <- Pvar_EWMA^0.5)

})

## ---- value-at-risk-block-38 ----
res_current_block <- "value-at-risk-block-38"
res_capture("value-at-risk-block-38-output-00", {
(VaR.ewma <- qnorm(0.99, 0, 1) * Psd_EWMA)

})

## ---- value-at-risk-block-39 ----
res_current_block <- "value-at-risk-block-39"
Results.updated <- Results.updated |>
  add_row(VaR.method = "Model building EWMA, original weights",
          VaR = VaR.ewma) |>
  arrange(VaR.method)
res_capture("value-at-risk-block-39-output-01", {
Results.updated

})

## ---- value-at-risk-block-40 ----
res_current_block <- "value-at-risk-block-40"
Table23.8 <- data.frame(Rsd * 100, diag(C)^0.5 * 100)
colnames(Table23.8) <- c("Equal obs. weights", "EWMA")
rownames(Table23.8) <- c("DJIA", "FTSE 100", "CAC 40", "Nikkei 225")
res_capture("value-at-risk-block-40-output-03", {
t(Table23.8)

})

## ---- value-at-risk-block-42 ----
res_current_block <- "value-at-risk-block-42"
W_benchmark <- alpha / 10000
W_benchmarkt <- data.frame(W_benchmark)
rownames(W_benchmarkt) <- c("DJIA", "FTSE 100", "CAC 40", "Nikkei 225")
res_capture("value-at-risk-block-42-output-03", {
t(W_benchmarkt)

})

## ---- value-at-risk-block-43 ----
res_current_block <- "value-at-risk-block-43"
R <- R * 100
R.tomorrow <- R.tomorrow * 100
stocks<- c("DJIA", "FTSE100", "CAC40", "Nikkei")
sigma <- var(R)
sd <- diag(sigma)^0.5
E <- colMeans(R)
E.tomorrow <- colMeans(R.tomorrow)
ones <- abs(E / E)
a <- c(t(ones) %*% solve(sigma) %*% ones)
b <- c(t(ones) %*% solve(sigma) %*% E)
c <- c(t(E) %*% solve(sigma) %*% E)
d <- c(a * c - (b^2))
g <- c(solve(sigma) %*% (c * ones - b * E) / d)
h <- c(solve(sigma) %*% (a * E - b * ones) / d)
ER <- seq(from = -0.3, to = 0.3, by = 0.0001)
S <- ER
W <- matrix(0, nrow = length(ER), ncol = length(stocks))
res_capture("value-at-risk-block-43-output-17", {
for(i in 1:length(ER)){
  W[i,] <- g + h * ER[i]
  ER[i] <- W[i,] %*% E
  S[i] <- (t(W[i,]) %*% sigma %*% W[i, ])^0.5
  }

})
W_min <- (solve(sigma) %*% ones) / a
R_min <- c(t(W_min) %*% E)
R_min.realized <- c(t(W_min) %*% E.tomorrow)
S_min <- c(t(W_min) %*% sigma %*% W_min)^0.5
W.cac40 <- g + h * E[3]
R_cac40 <- c(t(W.cac40) %*% E)
R_cac40.realized <- c(t(W.cac40) %*% E.tomorrow)
S_cac40 <- c(t(W.cac40) %*% sigma %*% W.cac40)^0.5
R_benchmark.realized = c(t(W_benchmark) %*% E.tomorrow)

## ---- value-at-risk-block-44 ----
res_current_block <- "value-at-risk-block-44"
W <- data.frame(W_benchmark, W_min, W.cac40, c(0.25, 0.25, 0.25, 0.25))
rownames(W) <- c("DJIA", "FTSE 100", "CAC 40", "Nikkei 225")
colnames(W) <- c("Benchmark weights",
                 "minimum variance", "CAC40 target return",
                 "equal 1/N")
res_capture("value-at-risk-block-44-output-03", {
t(W)

})

## ---- minimum-variance-and-original ----
res_current_block <- "minimum-variance-and-original"
res_plot_begin("minimum-variance-and-original")
res_plot_observed <- withVisible({
W_benchmark <- alpha / 10000
R_benchmark <- c(t(W_benchmark) %*% E)
S_benchmark <- c(t(W_benchmark) %*% sigma %*% W_benchmark)^0.5
local({
  allocations <- data.frame(label = c("Benchmark", "Minimum variance"),
                            risk = c(S_benchmark, S_min),
                            mean_return = c(R_benchmark, R_min))
  keys <- var_weight_keys(allocations$label, cbind(W_benchmark, W_min))
  var_opportunity_plot(S, ER, diag(sigma)^0.5, E, allocations, keys)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("minimum-variance-and-original", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- value-at-risk-block-48 ----
res_current_block <- "value-at-risk-block-48"
res_capture("value-at-risk-block-48-output-00", {
(R_min.realized <- c(t(W_min) %*% E.tomorrow))

})
res_capture("value-at-risk-block-48-output-01", {
(R_benchmark.realized = c(t(W_benchmark) %*% E.tomorrow))

})

## ---- three-allocations ----
res_current_block <- "three-allocations"
res_plot_begin("three-allocations")
res_plot_observed <- withVisible({
W_benchmark <- alpha / 10000
R_benchmark <- c(t(W_benchmark) %*% E)
S_benchmark <- c(t(W_benchmark) %*% sigma %*% W_benchmark)^0.5
W_1N <- c(0.25,0.25,0.25,0.25)
R_1N <- c(t(W_1N) %*% E)
S_1N <- c(t(W_1N) %*% sigma %*% W_1N)^0.5
local({
  allocations <- data.frame(
    label = c("Benchmark", "Minimum variance", "Equal weights"),
    risk = c(S_benchmark, S_min, S_1N),
    mean_return = c(R_benchmark, R_min, R_1N)
  )
  keys <- var_weight_keys(allocations$label, cbind(W_benchmark, W_min, W_1N))
  var_opportunity_plot(S, ER, diag(sigma)^0.5, E, allocations, keys)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("three-allocations", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- minimum-variance-returns ----
res_current_block <- "minimum-variance-returns"
res_plot_begin("minimum-variance-returns")
res_plot_observed <- withVisible({
set.seed(1)
M <- rnorm(10000, R_min, S_min)
hist(M, 100, xlim = c(-4, 4), ylim = c(0, 450), main = "",
     xlab = "One-day portfolio return (%)")
abline(v = R_min.realized, col = "blue", lwd = 3)
abline(v = quantile(M, 0.025), lty = 2)
abline(v = quantile(M, 0.975), lty = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("minimum-variance-returns", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- original-portfolio-returns ----
res_current_block <- "original-portfolio-returns"
res_plot_begin("original-portfolio-returns")
res_plot_observed <- withVisible({
set.seed(1)
H = rnorm(10000, R_benchmark, S_benchmark)
hist(H, 100, xlim = c(-4, 4), ylim = c(0, 450), main = "",
     xlab = "One-day portfolio return (%)")
abline(v = R_benchmark.realized, col = "blue", lwd = 3)
abline(v = quantile(H, 0.025), lty = 2)
abline(v = quantile(H, 0.975), lty = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("original-portfolio-returns", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- cac-returns ----
res_current_block <- "cac-returns"
res_plot_begin("cac-returns")
res_plot_observed <- withVisible({
set.seed(1)
Ca <- rnorm(10000, R_cac40, S_cac40)
hist(Ca, 100, xlim = c(-4, 4), ylim = c(0, 450), main = "",
     xlab = "One-day portfolio return (%)")
abline(v = R_cac40.realized, col = "blue", lwd = 3)
abline(v = quantile(Ca, 0.025), lty = 2)
abline(v = quantile(Ca, 0.975), lty = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("cac-returns", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- cac-target-allocation ----
res_current_block <- "cac-target-allocation"
res_plot_begin("cac-target-allocation")
res_plot_observed <- withVisible({
W_benchmark <- alpha / 10000
R_benchmark <- c(t(W_benchmark) %*% E)
S_benchmark <- c(t(W_benchmark) %*% sigma %*% W_benchmark)^0.5
local({
  allocations <- data.frame(label = c("Benchmark", "CAC 40 target"),
                            risk = c(S_benchmark, S_cac40),
                            mean_return = c(R_benchmark, R_cac40))
  keys <- var_weight_keys(allocations$label, cbind(W_benchmark, W.cac40))
  var_opportunity_plot(
    S, ER, diag(sigma)^0.5, E, allocations, keys,
    target_guide = list(index_slope = E[3] / sd[3], risk = S_cac40)
  )
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("cac-target-allocation", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- value-at-risk-block-57 ----
res_current_block <- "value-at-risk-block-57"
res_capture("value-at-risk-block-57-output-00", {
(R_min.realized)

})
res_capture("value-at-risk-block-57-output-01", {
(R_benchmark.realized)

})
res_capture("value-at-risk-block-57-output-02", {
(R_cac40.realized)

})

## ---- value-at-risk-block-58 ----
res_current_block <- "value-at-risk-block-58"
alpha2 <- c(W_min * 10000)
alpha3 <- c(W.cac40 * 10000)
Pvar2 <- t(alpha2) %*% Rcov %*% alpha2
Psd2 <- Pvar2^0.5
VaR.ew.optimal <- qnorm(0.99, 0, 1) * Psd2
Pvar3 <- t(alpha3) %*% Rcov %*% alpha3
Psd3 <- Pvar3^0.5
VaR.ew.optimal.cac <- qnorm(0.99, 0, 1) * Psd3

## ---- value-at-risk-block-59 ----
res_current_block <- "value-at-risk-block-59"
Results.updated <- Results.updated |>
  add_row(VaR.method =
        c("Model building equal observation weights, minimum variance weights",
          "Model building equal observation weights, targeting CAC40"),
          VaR = c(VaR.ew.optimal, VaR.ew.optimal.cac)) |>
  arrange(VaR.method)
res_capture("value-at-risk-block-59-output-01", {
Results.updated

})

## ---- value-at-risk-block-60 ----
res_current_block <- "value-at-risk-block-60"
Pvar2_EWMA <- t(alpha2) %*% C %*% alpha2
Psd2_EWMA <- Pvar2_EWMA^0.5
VaR.ewma.optimal <- qnorm(0.99, 0, 1) * Psd2_EWMA
res_capture("value-at-risk-block-60-output-03", {
VaR.ewma.optimal

})
Pvar3_EWMA <- t(alpha3) %*% C %*% alpha3
Psd3_EWMA <- Pvar3_EWMA^0.5
VaR.ewma.optimal.cac <- qnorm(0.99, 0, 1) * Psd3_EWMA
res_capture("value-at-risk-block-60-output-07", {
VaR.ewma.optimal.cac

})

## ---- value-at-risk-block-61 ----
res_current_block <- "value-at-risk-block-61"
Results.updated <- Results.updated |>
  add_row(VaR.method =
            c("Model building EWMA, minimum variance weights",
              "Model building EWMA, targeting CAC40"),
          VaR = c(VaR.ewma.optimal, VaR.ewma.optimal.cac)) |>
  arrange(VaR.method)
res_capture("value-at-risk-block-61-output-01", {
Results.updated

})

## ---- value-at-risk-block-62 ----
res_current_block <- "value-at-risk-block-62"
df.Adj.S <- df.Adj.S |>
  mutate(p2 = (alpha2[1] * SDJIA / DJIA[501]) +
             (alpha2[2] * SFTSE100 / AFTSE100[501]) +
             (alpha2[3] * SCAC40 / ACAC40[501]) +
             (alpha2[4] * SNikkei / ANikkei[501])) |>
  mutate(l2 = 10000 - p2) |> # Losses l
  mutate(p3 = (alpha3[1] * SDJIA / DJIA[501]) +
             (alpha3[2] * SFTSE100 / AFTSE100[501]) +
             (alpha3[3] * SCAC40 / ACAC40[501]) +
             (alpha3[4] * SNikkei / ANikkei[501])) |>
  mutate(l3 = 10000 - p3) # Losses l

## ---- value-at-risk-block-63 ----
res_current_block <- "value-at-risk-block-63"
l2 <- df.Adj.S |>
  filter(obs > 0 & obs < 501) |>
  select(l2) |>
  unlist()
l2.tomorrow <- df.Adj.S |>
  filter(obs == 501) |>
  select(l2) |>
  unlist()
l3 <- df.Adj.S |>
  filter(obs > 0 & obs < 501) |>
  select(l3) |>
  unlist()
l3.tomorrow <- df.Adj.S |>
  filter(obs == 501) |>
  select(l3) |>
  unlist()

## ---- original-allocation-losses ----
res_current_block <- "original-allocation-losses"
res_plot_begin("original-allocation-losses")
res_plot_observed <- withVisible({
plot(l, type = "h", ylim = c(-600, 600), lwd = 2,
     xlab = "500 scenarios (sorted by historical date)",
ylab = "Portfolio gains (-) and losses (+)",
col = ifelse(l < 0, "blue", "red"))
abline(0, 0)
abline(v = 0)
abline(h = max(l), lty = 2)
abline(h = min(l), lty = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("original-allocation-losses", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- value-at-risk-block-65 ----
res_current_block <- "value-at-risk-block-65"
res_capture("value-at-risk-block-65-output-00", {
sort(l)[496]

})

## ---- minimum-variance-losses ----
res_current_block <- "minimum-variance-losses"
res_plot_begin("minimum-variance-losses")
res_plot_observed <- withVisible({
plot(l2, type = "h", ylim = c(-600, 600), lwd = 2,
     xlab = "500 scenarios (sorted by historical date)",
     ylab = "Portfolio gains (-) and losses (+)",
     col = ifelse(l2 < 0, "blue", "red"))
abline(0, 0)
abline(v = 0)
abline(h = max(l2), lty = 2)
abline(h = min(l2), lty = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("minimum-variance-losses", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- value-at-risk-block-67 ----
res_current_block <- "value-at-risk-block-67"
res_capture("value-at-risk-block-67-output-00", {
sort(l2)[496]

})

## ---- value-at-risk-block-68 ----
res_current_block <- "value-at-risk-block-68"
Results.updated <- Results.updated |>
  add_row(VaR.method = "Fifth-worst historical loss, minimum variance weights",
          VaR = sort(l2)[496]) |>
  arrange(VaR.method)
res_capture("value-at-risk-block-68-output-01", {
Results.updated

})

## ---- cac-target-losses ----
res_current_block <- "cac-target-losses"
res_plot_begin("cac-target-losses")
res_plot_observed <- withVisible({
plot(l3, type = "h", ylim = c(-600, 600), lwd = 2,
     xlab = "500 scenarios (sorted by historical date)",
     ylab = "Portfolio gains (-) and losses (+)",
     col = ifelse(l3 < 0, "blue", "red"))
abline(0, 0)
abline(v = 0)
abline(h = max(l3), lty = 2)
abline(h = min(l3), lty = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("cac-target-losses", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- value-at-risk-block-70 ----
res_current_block <- "value-at-risk-block-70"
res_capture("value-at-risk-block-70-output-00", {
sort(l3)[496]

})

## ---- value-at-risk-block-71 ----
res_current_block <- "value-at-risk-block-71"
Results.updated <- Results.updated |>
  add_row(VaR.method = "Fifth-worst historical loss, CAC 40 target-return weights",
          VaR = sort(l3)[496]) |>
  arrange(VaR.method)
res_capture("value-at-risk-block-71-output-01", {
Results.updated

})

## ---- historical-portfolio-changes ----
res_current_block <- "historical-portfolio-changes"
res_plot_begin("historical-portfolio-changes")
res_plot_observed <- withVisible({
local({
  allocations <- list(Benchmark = l, "Minimum variance" = l2,
                      "CAC 40 target" = l3)
  scenarios <- data.frame(
    scenario = sequence(lengths(allocations)),
    loss = unlist(allocations, use.names = FALSE),
    allocation = factor(rep(names(allocations), lengths(allocations)),
                        levels = names(allocations))
  )
  scenarios$sign <- ifelse(scenarios$loss < 0, "Gain", "Loss")
  extremes <- scenarios |>
    group_by(allocation) |>
    summarize(low = min(loss), high = max(loss), .groups = "drop")
  ggplot(scenarios, aes(x = scenario, y = loss)) +
    geom_hline(yintercept = 0, colour = "#536677", linewidth = 0.3) +
    geom_vline(xintercept = 0, colour = "#536677", linewidth = 0.3) +
    geom_segment(aes(xend = scenario, yend = 0, colour = sign),
                 alpha = 0.82, linewidth = 0.38) +
    geom_hline(data = extremes, aes(yintercept = low), linetype = 2,
               colour = "#536677", linewidth = 0.4) +
    geom_hline(data = extremes, aes(yintercept = high), linetype = 2,
               colour = "#536677", linewidth = 0.4) +
    facet_wrap(~ allocation, ncol = 1) +
    scale_colour_manual(values = var_loss_colours) +
    scale_x_continuous(breaks = seq(0, 500, by = 100)) +
    scale_y_continuous(breaks = seq(-600, 600, by = 300)) +
    coord_cartesian(xlim = c(0, 500), ylim = c(-600, 600), expand = FALSE) +
    labs(x = "Historical scenario (in date order)",
         y = "One-day loss (USD thousands)", colour = NULL) +
    judgment_figure_theme()
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("historical-portfolio-changes", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- value-at-risk-block-73 ----
res_current_block <- "value-at-risk-block-73"
lq <- quantile(l, c(0.25, 0.5, 0.75))
lq2 <- quantile(l2, c(0.25, 0.5, 0.75))
lq3 <- quantile(l3, c(0.25, 0.5, 0.75))
ll <- data.frame(lq, lq2, lq3)
colours <- c("red", "orange", "blue")

## ---- portfolio-loss-quantiles ----
res_current_block <- "portfolio-loss-quantiles"
res_plot_begin("portfolio-loss-quantiles")
res_plot_observed <- withVisible({
plot_colours <- var_allocation_colours[c("Benchmark", "Minimum variance", "CAC 40 target")]
barplot(as.matrix(t(ll)), beside = TRUE, col = plot_colours,
        ylim = c(-60, 60), xlab = "Quantiles",
        ylab = "One-day loss (USD thousands)")
legend("topleft", c("Benchmark","Minimum variance",
                    "CAC40 target return"), cex = 1.3, bty = "n",
       fill = plot_colours)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("portfolio-loss-quantiles", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- value-at-risk-modern ----
source(file.path(res_module_dir, "market-panel.R"), local = TRUE)
source(file.path(res_module_dir, "modern.R"), local = TRUE)
modern_risk_results <- modern_risk(
  read_market_panel(res_input_dir),
  historical_risk_weights(file.path(res_input_dir, "dataR.txt"))
)
modern_risk_forecasts <- modern_risk_results$latest
modern_risk_coverage <- modern_risk_results$summary
modern_risk_march <- modern_risk_results$march
modern_risk_march_99 <- modern_risk_march[modern_risk_march$level == 0.99, , drop = FALSE]
modern_risk_march_tail <- modern_risk_results$march_tail
res_result_names <- c(res_result_names, "modern_risk_forecasts", "modern_risk_coverage",
  "modern_risk_march", "modern_risk_march_99", "modern_risk_march_tail")
