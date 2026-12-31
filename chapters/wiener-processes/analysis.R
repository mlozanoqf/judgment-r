## ---- wiener-processes-block-01 ----
res_current_block <- "wiener-processes-block-01"
TT <- 5
N <- 10000
dt <- TT / N
Time <- seq(from = dt, to = TT, by = dt)
set.seed(560746) # for reproducibility purposes.
delta_z <- rnorm(N, 0, 1) * dt^0.5 
z <- 25 + cumsum(delta_z) # The initial level is 25.

## ---- wiener-path ----
res_current_block <- "wiener-path"
res_plot_begin("wiener-path")
res_plot_observed <- withVisible({
plot(c(0, Time), c(25, z), type = "l",
     ylab = expression(25 + W[t]), xlab = "Time (years)")
lines(c(0, Time), seq(25, 25 + sum(delta_z), length.out = N + 1),
      lty = 2, col = "purple")
points(0, 25, col = "#165A96", cex = 2, pch = 16)
points(Time[N], z[N], col = "#C55616", cex = 2, pch = 16)
legend("topleft", legend = c("Initial level 25", paste("Terminal level", round(z[N], 2))),
       col = c("#165A96", "#C55616"), pch = 16, bty = "n")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("wiener-path", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-processes-block-04 ----
res_current_block <- "wiener-processes-block-04"
set.seed(365633)
mat.delta_z <- matrix(rnorm(100 * N, mean = 0, sd = 1) * sqrt(dt), 100, N) 
mat.z1 <- 25 + t(apply(mat.delta_z, 1, cumsum)) 
mat.z <- t(cbind(matrix(25, 100), mat.z1))
Time2 <- c(0, Time)
pred <- mean(mat.z[(N + 1), ])
rangetop <- pred + qnorm(0.975) * var(mat.z[(N + 1), ])^0.5
rangedown <- pred - qnorm(0.975) * var(mat.z[(N + 1), ])^0.5

## ---- wiener-100-paths ----
res_current_block <- "wiener-100-paths"
res_plot_begin("wiener-100-paths")
res_plot_observed <- withVisible({

local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  matplot(Time2, mat.z, type = "l", lty = 1, col = rgb(0, 0, 1, 0.3),
          ylab = expression(25 + W[t]), xlab = "Time (years)")
  abline(h = pred, lty = 2, col = "#C55616")
  abline(h = c(rangetop, rangedown), lty = 3, col = "grey30")
  points(0, 25, pch = 16, cex = 1.5)
  points(TT, pred, col = "#C55616", pch = 16, cex = 1.5)
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, bty = "n", cex = 0.8,
         c("Terminal sample mean", "Same-sample normal reference limits"),
         col = c("#C55616", "grey30"), lty = c(2, 3), lwd = 2)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("wiener-100-paths", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-processes-block-06 ----
res_current_block <- "wiener-processes-block-06"
res_capture("wiener-processes-block-06-output-00", {
sum(mat.z[(N + 1), ] > rangetop)

})
res_capture("wiener-processes-block-06-output-01", {
sum(mat.z[(N + 1), ] < rangedown)

})

## ---- wiener-processes-block-07 ----
res_current_block <- "wiener-processes-block-07"
res_capture("wiener-processes-block-07-output-00", {
summary(mat.z[(N + 1), ])

})

## ---- levels-and-increments ----
res_current_block <- "levels-and-increments"
res_plot_begin("levels-and-increments")
res_plot_observed <- withVisible({
set.seed(1)
delta_z <- rnorm(N, 0, 1) * dt^0.5 
z <- 25 + cumsum(delta_z)
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
par(mfrow = c(2, 2), mai = c(0.4, 0.4, 0.4, 0.4))
par(pty = "s")
plot(Time, z, type = "l", xlim = c(0, TT), ylim = c(22.5, 26),
     main = "Full 5-year period", ylab = "z", xlab = "Time")
plot(Time, delta_z, type = "h", xlim = c(0, TT),
     main = "Full 5-year period", 
     ylab = expression(paste(Delta,z)), xlab = "Time")
abline(h = 0, lty = 2, col = "orange", lwd = 2)
plot(Time, z, type = "l", xlim = c(0, 1/12), ylim = c(24.9, 25.35),
     main = "Zoom: first month only", xlab = "Time")
plot(Time, delta_z, type = "h", xlim = c(0, 1/12), 
     col = ifelse(delta_z < 0, "red", "blue"), ylim = c(-0.055, 0.055),
     main = "Zoom: first month only", 
     ylab = expression(paste(Delta,z)), xlab = "Time")
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("levels-and-increments", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-time-grids ----
res_current_block <- "wiener-time-grids"
res_plot_begin("wiener-time-grids")
res_plot_observed <- withVisible({
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
par(mfrow = c(2, 2), mai = c(0.4, 0.4, 0.4, 0.4))
par(pty = "s")
plot(Time[(seq(from = 1, to = N, length.out = 10))],
     z[(seq(from = 1, to = N, length.out = 10))], type = "l",
     ylim = c(22.5, 26), main = expression(paste("Large ",Delta,t)),
     ylab = "z")
abline(v = 0, lty = 2)
abline(v = 5, lty = 2)
plot(Time[(seq(from = 1, to = N, length.out = 100))],
     z[(seq(from = 1, to = N, length.out = 100))], type = "l", 
     ylim = c(22.5, 26), ylab = "z", 
     main = expression(paste("Small ",Delta,t)))
abline(v = 0, lty = 2)
abline(v = 5 , lty = 2)
plot(Time[(seq(from = 1, to = N, length.out = 1000))],
     z[(seq(from = 1, to = N, length.out = 1000))], type = "l", 
     ylim = c(22.5, 26), ylab = "z", 
     main = expression(paste("Even smaller ",Delta,t)))
abline(v = 0, lty = 2)
abline(v = 5 , lty = 2)
plot(Time, z, type = "l", ylim = c(22.5, 26), # length 10,000
     main = "10,000 grid points")
abline(v = 0, lty = 2)
abline(v = 5, lty = 2)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("wiener-time-grids", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-processes-block-10 ----
res_current_block <- "wiener-processes-block-10"
res_capture("wiener-processes-block-10-output-00", {
mean(delta_z) # should be zero

})
res_capture("wiener-processes-block-10-output-01", {
var(delta_z)^0.5 # should be dt^.5

})
res_capture("wiener-processes-block-10-output-02", {
dt^0.5

})
res_capture("wiener-processes-block-10-output-03", {
var(delta_z) # should be dt

})
res_capture("wiener-processes-block-10-output-04", {
dt

})

## ---- wiener-processes-block-11 ----
res_current_block <- "wiener-processes-block-11"
TT <- 50
N <- 200
dt <- TT / N
Time <- seq(from = 0, to = TT, by = dt)
set.seed(123)
delta_z <- 1.5 * rnorm(N, 0, 1) * dt^0.5
delta_x <- (0.3 * dt) + delta_z
x <- c(0, cumsum(delta_x))
z <- c(0, cumsum(delta_z))

## ---- drift-and-diffusion ----
res_current_block <- "drift-and-diffusion"
res_plot_begin("drift-and-diffusion")
res_plot_observed <- withVisible({

local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  plot(Time, x, type = "l", lwd = 2.5, ylim = range(x, z, 0.3 * Time),
       xlab = "Time (years)", ylab = "Accumulated level")
  lines(Time, z, col = "#C55616", lty = 3, lwd = 2)
  lines(Time, 0.3 * Time, col = "#165A96", lty = 2, lwd = 2)
  abline(h = 0, col = "grey70")
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, ncol = 3, bty = "n", cex = 0.75,
         c("Total path", "Drift", "Stochastic part"),
         col = c("black", "#165A96", "#C55616"), lty = c(1, 2, 3), lwd = 2)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("drift-and-diffusion", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- generalized-wiener-zoom ----
res_current_block <- "generalized-wiener-zoom"
res_plot_begin("generalized-wiener-zoom")
res_plot_observed <- withVisible({

local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  shown <- Time <= 1
  plot(Time[shown], x[shown], type = "b", lwd = 2.5,
       ylim = range(x[shown], z[shown], 0.3 * Time[shown]),
       xlab = "Time (years)", ylab = "Accumulated level")
  lines(Time[shown], z[shown], col = "#C55616", lty = 3, lwd = 2, type = "b")
  lines(Time[shown], 0.3 * Time[shown], col = "#165A96", lty = 2, lwd = 2, type = "b")
  abline(h = 0, col = "grey70")
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, ncol = 3, bty = "n", cex = 0.75,
         c("Total path", "Drift", "Stochastic part"),
         col = c("black", "#165A96", "#C55616"), lty = c(1, 2, 3), lwd = 2)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("generalized-wiener-zoom", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- drift-comparison ----
res_current_block <- "drift-comparison"
res_plot_begin("drift-comparison")
res_plot_observed <- withVisible({
set.seed(123)
delta_xlow <- (0.15 * dt) + delta_z
xlow <- c(0, cumsum(delta_xlow))

local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  plot(Time, xlow, type = "l", lwd = 2.5,
       ylim = range(xlow, x, z, 0.3 * Time), ylab = "Accumulated level", xlab = "Time (years)")
  lines(Time, x, col = "grey50", lwd = 1.8)
  lines(Time, z, col = "#C55616", lty = 3, lwd = 2)
  lines(Time, 0.15 * Time, col = "#165A96", lty = 2, lwd = 2)
  lines(Time, 0.3 * Time, col = "grey50", lty = 4, lwd = 1.8)
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, ncol = 3, bty = "n", cex = 0.72,
         c("Original path", "Reduced-drift path", "Drift 0.30", "Drift 0.15", "Shared stochastic part"),
         col = c("grey50", "black", "grey50", "#165A96", "#C55616"),
         lty = c(1, 1, 4, 2, 3), lwd = 2)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("drift-comparison", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- diffusion-comparison ----
res_current_block <- "diffusion-comparison"
res_plot_begin("diffusion-comparison")
res_plot_observed <- withVisible({
set.seed(123)
delta_zhigh <- 3 * rnorm(N, 0, 1) * dt^0.5
delta_xhigh <- (0.3 * dt) + delta_zhigh
xhigh <- c(0, cumsum(delta_xhigh))
zhigh <- c(0, cumsum(delta_zhigh))

local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  plot(Time, xhigh, type = "l", lwd = 2.5,
       ylim = range(xhigh, x, zhigh, z, 0.3 * Time), ylab = "Accumulated level", xlab = "Time (years)")
  lines(Time, x, col = "grey50", lwd = 1.8)
  lines(Time, zhigh, col = "#C55616", lty = 3, lwd = 2)
  lines(Time, z, col = "grey50", lty = 3, lwd = 1.8)
  lines(Time, 0.3 * Time, col = "#165A96", lty = 2, lwd = 2)
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, ncol = 3, bty = "n", cex = 0.72,
         c("Higher-diffusion path", "Original path", "Drift", "Higher stochastic part", "Original stochastic part"),
         col = c("black", "grey50", "#165A96", "#C55616", "grey50"),
         lty = c(1, 1, 2, 3, 3), lwd = 2)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("diffusion-comparison", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-processes-block-16 ----
res_current_block <- "wiener-processes-block-16"
weekly_S0 <- 100
weekly_mu <- 0.15
weekly_sig <- 0.30
weekly_dt <- 1 / 52
weekly_steps <- 10L
set.seed(19256)
S <- numeric(weekly_steps + 1L)
S[1] <- weekly_S0
epsilon <- delta_S <- numeric(weekly_steps)
for (i in seq_len(weekly_steps)) {
  epsilon[i] <- rnorm(1)
  delta_S[i] <- weekly_mu * weekly_dt * S[i] +
    weekly_sig * sqrt(weekly_dt) * epsilon[i] * S[i]
  S[i + 1L] <- S[i] + delta_S[i]
}
epsilon <- c(epsilon, NA_real_)
delta_S <- c(delta_S, NA_real_)
results <- data.frame(Week = 0:weekly_steps, S, epsilon, delta_S)
res_capture("wiener-processes-block-16-output-09", { results })

## ---- wiener-processes-block-17 ----
res_current_block <- "wiener-processes-block-17"
rho <- 0.8
TT <- 1
steps <- 1000
dt <- TT / steps
Time <- seq(from = dt, to = TT, by = dt)
set.seed(123)
e1 <- rnorm(steps, 0, 1)
e2 <- rho * e1 + ((1 - rho^2)^0.5) * rnorm(steps, 0, 1)
delta_z1 <- 1.5 * e1 * dt^0.5
delta_z2 <- 1.5 * e2 * dt^0.5
delta_x1 <- (0.3 * dt) + delta_z1
delta_x2 <- (0.3 * dt) + delta_z2
x1 <- cumsum(delta_x1)
x2 <- cumsum(delta_x2)
x <- c(x1, x2)

## ---- correlated-processes ----
res_current_block <- "correlated-processes"
res_plot_begin("correlated-processes")
res_plot_observed <- withVisible({

local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  plot(Time, x1, type = "l", lwd = 2, ylim = range(x1, x2),
       ylab = "Accumulated level", xlab = "Time (years)")
  lines(Time, x2, col = "#C55616", lty = 2, lwd = 2)
  abline(h = 0, col = "grey70")
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, ncol = 2, bty = "n",
         c("Process x1", "Process x2"), col = c("black", "#C55616"), lty = c(1, 2), lwd = 2)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("correlated-processes", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-processes-block-19 ----
res_current_block <- "wiener-processes-block-19"
S0 <- 40
mu <- 0.16
sig <- 0.2
TT <- 0.5
nSteps <- 180
dt <- TT / nSteps
gbm_time <- seq(0, TT, length.out = nSteps + 1)
mean.logST <- log(S0)+(mu - (sig^2 / 2)) * TT
variance.logST <- sig^2 * TT
lower.ST <- exp(mean.logST + qnorm(0.025) * variance.logST^0.5)
upper.ST <- exp(mean.logST + qnorm(0.975) * variance.logST^0.5)
res_capture("wiener-processes-block-19-output-00", {
mu * dt

})
res_capture("wiener-processes-block-19-output-01", {
sig * dt^0.5

})

## ---- euler-100-paths ----
res_current_block <- "euler-100-paths"
res_plot_begin("euler-100-paths")
res_plot_observed <- withVisible({
set.seed(10101010)
for(j in 1:100) {
  delta_S <- NULL 
  S <- numeric(nSteps + 1)
  S[1] <- S0
  epsilon <- NULL 
  for(i in 1:nSteps) {
    epsilon[i] <- rnorm(1, 0, 1)
    delta_S[i] <- mu * dt * S[i] + sig * (dt^0.5) *
      epsilon[i] * S[i]
    S[i+1] <- S[i] + delta_S[i]
    }
  if (j==1) {
    plot(gbm_time, S, type = "l", ylim = c(30, 60),
         ylab = "Stock level", xlab = "Time (years)")
    points(0, S0, pch = 19, col = "blue", cex = 3)
    abline(h = 10, col = "red", lwd = 3)
    }
  lines(gbm_time, S)
  }
abline(h = lower.ST, lwd = 2, col = "red")
abline(h = upper.ST, lwd = 2, col = "red")
abline(v = TT, lwd = 2, col = "red")
legend("topleft", "Terminal 2.5% and 97.5% quantiles at T",
       col = "red", lty = 1, bty = "n", cex = 0.7)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("euler-100-paths", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-processes-block-21 ----
res_current_block <- "wiener-processes-block-21"
S0 <- 40
mu <- 0.16
sig <- 0.2
TT <- 0.5
nSteps <- 180
dt <- TT / nSteps
nDays <- nSteps / TT # Number of grid steps per year.
gbm_time <- seq(0, TT, length.out = nSteps + 1)
mean.logST <- log(S0)+(mu - (sig^2 / 2)) * TT
variance.logST <- sig^2 * TT
lower.ST <- exp(mean.logST + qnorm(0.025) * variance.logST^0.5)
upper.ST <- exp(mean.logST + qnorm(0.975) * variance.logST^0.5)
gbm_seed <- 3L
set.seed(gbm_seed)
nSim <- 1000
SP_sim <- matrix(0, nrow = nSteps + 1, ncol = nSim)
res_capture("wiener-processes-block-21-output-13", {
for(i in 1:nSim){
  SVec <- rep(0, nSteps + 1)
  SVec[1] <- S0
  for(j in 2:(nSteps + 1)){
    DeltaS <- mu * SVec[j - 1] * dt + sig * SVec[j - 1] *
      rnorm(1) * dt^0.5
    SVec[j] <- SVec[j - 1] + DeltaS
  }
  SP_sim[, i] <- SVec
}

})

## ---- euler-1000-paths ----
res_current_block <- "euler-1000-paths"
res_plot_begin("euler-1000-paths")
res_plot_observed <- withVisible({
matplot(gbm_time, SP_sim, type = 'l', col = rgb(0, 0, 1 ,0.3), lty = 1,
        ylab = "Stock level",
        xlab = "Time (years)")
points(0, S0, pch = 19, cex = 3)
abline(h = lower.ST)
abline(h = upper.ST)
abline(v = TT)
legend("topleft", "Terminal 2.5% and 97.5% quantiles at T",
       col = "black", lty = 1, bg = "white", cex = 0.7)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("euler-1000-paths", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-processes-block-23 ----
res_current_block <- "wiener-processes-block-23"
res_capture("wiener-processes-block-23-output-00", {
mean(SP_sim[nrow(SP_sim), ] >= lower.ST &
       SP_sim[nrow(SP_sim), ] <= upper.ST)

})

## ---- wiener-processes-block-24 ----
res_current_block <- "wiener-processes-block-24"
mean.logST <- log(S0)+(mu - (sig^2 / 2)) * TT
variance.logST <- sig^2 * TT
lower.ST <- exp(mean.logST + qnorm(0.025) * variance.logST^0.5)
upper.ST <- exp(mean.logST + qnorm(0.975) * variance.logST^0.5)
res_capture("wiener-processes-block-24-output-08", {
lower.ST

})
res_capture("wiener-processes-block-24-output-09", {
upper.ST

})


## ---- wiener-processes-hull-integral ----
res_current_block <- "wiener-processes-hull-integral"
hull_bs_integral <- hull_lognormal_check()
res_capture("wiener-processes-hull-integral-output-01", { hull_bs_integral })

## ---- wiener-processes-call-implied-volatility ----
res_current_block <- "wiener-processes-call-implied-volatility"
call_implied_volatility <- local({
  spot <- strike <- 50
  rate <- 0.05
  maturity <- 1
  quote <- 6.50
  price <- function(sigma) c.bs(spot, strike, rate, maturity, sigma)
  price_error <- function(sigma) price(sigma) - quote
  bracket <- c(0, 1)
  lower <- price(bracket[1])
  upper_bracket <- price(bracket[2])
  stopifnot(quote > lower, quote < spot, quote < upper_bracket)
  solution <- uniroot(price_error, interval = bracket, tol = 1e-12,
                      check.conv = TRUE)$root
  repriced <- price(solution)
  stopifnot(abs(repriced - quote) < 1e-10)
  data.frame(spot, strike, rate, maturity, quote, lower, upper_bracket,
             implied_volatility = solution, repriced)
})

## ---- wiener-processes-hull-paired ----
res_current_block <- "wiener-processes-hull-paired"
hull_paired <- hull_paired_gbm(S0 = S0, mu = mu, sigma = sig, horizon = TT)
res_capture("wiener-processes-hull-paired-output-01", { hull_paired$summary })

## ---- wiener-processes-hull-bias ----
res_current_block <- "wiener-processes-hull-bias"
res_capture("wiener-processes-hull-bias-output-01", { hull_paired$bias })

## ---- euler-versus-exact ----
res_current_block <- "euler-versus-exact"
res_plot_begin("euler-versus-exact")
res_plot_observed <- withVisible({
  local({
    saved_par <- par(no.readonly = TRUE)
    on.exit({
      par(saved_par)
      par(cex = saved_par$cex, mex = saved_par$mex)
    })
    par(mfrow = c(1, 1), mar = c(6.5, 4.8, 1.2, 1))
    path <- hull_paired$sample_path[["12"]]
    plot(path$Time, path$Exact, type = "l", lwd = 2.5, col = "#165A96",
         xlab = "Time (years)", ylab = "Stock price (USD)",
         ylim = range(path$Exact, path$Euler))
    lines(path$Time, path$Euler, col = "#C55616", lwd = 1.8, lty = 2)
    legend(grconvertX(0.5, "ndc", "user"), grconvertY(0.025, "ndc", "user"),
           c("Exact transition", "Euler, 12 steps"),
           col = c("#165A96", "#C55616"), lty = c(1, 2), lwd = c(2.5, 1.8),
           xjust = 0.5, yjust = 0, xpd = NA, ncol = 2, bty = "n", cex = 0.85)
  })
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("euler-versus-exact", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-processes-hull-precision ----
res_current_block <- "wiener-processes-hull-precision"
res_capture("wiener-processes-hull-precision-output-01", { hull_paired$precision })

## ---- wiener-processes-hull-coverage ----
res_current_block <- "wiener-processes-hull-coverage"
hull_coverage <- hull_coverage_check(SP_sim[nrow(SP_sim), ], lower.ST, upper.ST)
# Reuse this Euler simulation's seed and column-by-column shock ordering.
hull_coverage$Exact_count <- hull_with_seed(gbm_seed, {
  steps_used <- nrow(SP_sim) - 1L
  paths_used <- ncol(SP_sim)
  shocks <- matrix(rnorm(steps_used * paths_used), steps_used, paths_used)
  terminal <- S0 * exp((mu - sig^2 / 2) * TT +
                        sig * sqrt(TT / steps_used) * colSums(shocks))
  sum(terminal >= lower.ST & terminal <= upper.ST)
})
res_capture("wiener-processes-hull-coverage-output-01", { hull_coverage })

## ---- wiener-processes-hull-mc ----
res_current_block <- "wiener-processes-hull-mc"
hull_mc <- hull_option_mc()
res_capture("wiener-processes-hull-mc-output-01", { hull_mc$table })

## ---- wiener-processes-barrier-mesh ----
res_current_block <- "wiener-processes-barrier-mesh"
barrier_mesh <- barrier_mesh_example()
res_capture("wiener-processes-barrier-mesh-output-01", { barrier_mesh$summary })

## ---- heat-diffusion ----
res_current_block <- "heat-diffusion"
res_plot_begin("heat-diffusion")
res_plot_observed <- withVisible({
  local({
    # Two clocks. The same line style identifies seconds on the rod
    # and months to expiration on the call. Only the update rule is shared.
    elapsed <- c(0, 1, 3, 6, 12)
    alpha <- 0.5             # square centimetres per second
    ambient <- 20            # degrees Celsius
    peak <- 60
    dx <- 0.05
    x <- seq(-20, 20, by = dx)
    warm <- ambient + (peak - ambient) * exp(-x^2 / 2)
    rod <- sapply(elapsed, function(seconds) {
      if (seconds == 0) return(warm)
      n <- max(1, round(4 * alpha * seconds / dx^2))
      heat_profile(warm, dx, alpha, seconds / n, rep(ambient, n))
    })

    strike <- 50
    rate <- 0.05
    sigma <- 0.30
    spots <- strike * seq(0.6, 1.4, length.out = 161)
    calls <- sapply(elapsed, function(months) {
      if (months == 0) return(pmax(spots - strike, 0))
      heat_call(spots, strike, rate, sigma, months / 12, 0.005)$price
    })

    saved <- par(no.readonly = TRUE)
    on.exit(par(saved))
    par(mfrow = c(1, 2), mar = c(4.1, 3.7, 2.7, 0.8), oma = c(2.1, 0, 0, 0),
        mgp = c(2.2, 0.55, 0), tcl = -0.25, las = 1, family = "sans",
        cex = 0.84, fg = "#364559", col.axis = "#364559", bty = "l")
    colors <- c("#1C2833", "#187B9B", "#248455", "#8A57A2", "#C24B16")
    styles <- c(1, 3, 2, 5, 1)
    widths <- c(1.7, 2.0, 2.0, 2.0, 2.4)
    plot(NA, xlim = c(-7, 7), ylim = c(19, peak + 2), xaxs = "i", yaxs = "i",
         main = "A   Heat along a rod", xlab = "Position (cm)",
         ylab = expression(paste("Temperature (",degree,"C)")), cex.main = 1.05)
    abline(h = seq(20, peak, 10), col = "#E2E6EA")
    matlines(x, rod, col = colors, lty = styles, lwd = widths)
    points(rep(0, 5), rod[which.min(abs(x)), ], pch = 16, col = colors)
    plot(NA, xlim = range(spots), ylim = c(-0.6, max(calls) * 1.04),
         main = "B   European call", xlab = "Stock price (USD)",
         ylab = "Call value (USD)", xaxs = "i", yaxs = "i", cex.main = 1.05)
    abline(h = pretty(c(0, max(calls))), col = "#E2E6EA")
    abline(v = strike, col = "#939FAB", lty = 3)
    matlines(spots, calls, col = colors, lty = styles, lwd = widths)
    points(rep(strike, 5), calls[which.min(abs(spots - strike)), ],
           pch = 16, col = colors)
    legend(grconvertX(0.5, "ndc", "user"), grconvertY(0.02, "ndc", "user"),
           c("0 s / expiry", "1 s / 1 mo", "3 s / 3 mo", "6 s / 6 mo", "12 s / 12 mo"),
           col = colors, lty = styles, lwd = widths, ncol = 5, bty = "n",
           xjust = 0.5, yjust = 0, xpd = NA, cex = 0.85, seg.len = 1.7, x.intersp = 0.45)
  })
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("heat-diffusion", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-processes-heat-grid ----
res_current_block <- "wiener-processes-heat-grid"
heat_prices <- local({
  spot <- strike <- 50
  rate <- 0.05
  sigma <- 0.30
  years <- 1
  exact <- c.bs(spot, strike, rate, years, sigma)
  grids <- lapply(c(0.005, 0.0025), function(dy) {
    fit <- heat_call(spot, strike, rate, sigma, years, dy)
    data.frame(dy, steps = fit$steps, heat = fit$price,
               formula = exact, error = abs(fit$price - exact))
  })
  do.call(rbind, grids)
})
res_capture("wiener-processes-heat-grid-output-01", { heat_prices })
