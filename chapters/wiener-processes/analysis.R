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

## ---- wiener-processes-heat-map ----
res_current_block <- "wiener-processes-heat-map"
heat_map <- data.frame(
  Question = c("Where?", "Starting profile", "Clock", "Rate of spread",
               "Local shape", "Reading", "Conversion"),
  Rod = c("Position along the metal", "Initial temperature", "Seconds elapsed",
          "Thermal diffusivity", "Curvature in distance", "Temperature at the probe",
          "Degrees above baseline"),
  Call = c("Shifted log price", "Payment at expiration", "Years to expiration",
           "Half the variance rate", "Curvature in shifted log price",
           "Value in expiration dollars", "Scale, then discount to today")
)
res_capture("wiener-processes-heat-map-output-01", { heat_map })

## ---- metal-computer ----
res_current_block <- "metal-computer"
res_plot_begin("metal-computer")
res_plot_observed <- withVisible({
  local({
    sigma <- 0.30
    rate <- 0.05
    strike <- spot <- 50
    years <- c(0, 0.25, 1)
    # Heat diffusion on the left. Price the call independently on the right.
    saved <- par(no.readonly = TRUE)
    on.exit(par(saved))
    par(mfrow = c(3, 2), mar = c(0.65, 3.1, 1.4, 0.55),
        oma = c(2.4, 0, 1.7, 0.5), family = "sans", las = 1, tcl = -0.18,
        mgp = c(1.25, 0.35, 0), cex = 0.80, col.axis = "#37465B")
    ink <- "#172E43"
    copper <- "#B34018"
    blue <- "#12698C"
    hues <- colorRampPalette(c("#1B568C","#65B8CD","#FAE4A2","#E2813A","#B33518"))(256)
    for (i in seq_along(years)) {
      t <- years[i]
      rod <- call_rod(t, sigma, rate, spot, strike)
      keep <- abs(rod$z) <= 3
      z <- rod$z[keep]
      y <- rod$y[keep]
      temp <- rod$temperature[keep]
      # Invert the coordinate shift for each point before calling Black-Scholes.
      prices <- strike * exp(y - (rate - sigma^2 / 2) * t)
      u <- exp(rate * t) * c.bs(prices, strike, rate, t, sigma)
      at <- log(spot / strike) + (rate - sigma^2 / 2) * t
      value <- exp(rate * t) * c.bs(spot, strike, rate, t, sigma)
      for (left in c(TRUE, FALSE)) {
        xx <- if (left) z else y
        yy <- if (left) temp else u
        origin <- if (left) 20 else 0
        step <- if (left) 2 else 10
        ticks <- origin + step * 0:2
        accent <- if (left) copper else blue
        marker <- if (left) rod$probe else at
        level <- if (left) rod$reading else value
        plot.new()
        plot.window(range(xx), origin + step * c(-0.47, 2.35), xaxs = "i", yaxs = "i")
        abline(h = ticks, col = "#D7DFE5", lwd = 0.8)
        axis(2, at = ticks, col = NA, col.ticks = NA, cex.axis = 0.94)
        if (i == 1) {
          title <- if (left) expression(bold("A   Metal rod")~"("*degree*"C)") else
            "B   Undiscounted call (USD)"
          mtext(title, 3, line = 1.35, cex = 0.86, font = 2, col = ink)
        }
        if (i > 1) {
          initial <- if (left) rod$initial[keep] else strike * pmax(expm1(y), 0)
          lines(xx, initial, lty = 2, lwd = 1.6, col = "#788793")
        }
        if (left) {
          # One fixed temperature scale for the three strips.
          pigment <- hues[1 + round(255 * pmin(1, pmax(0, (temp - 20) / 4)))]
          rasterImage(as.raster(matrix(pigment, nrow = 1)), min(z), origin - 0.43 * step,
                      max(z), origin - 0.14 * step)
          rect(min(z), origin - 0.43 * step, max(z), origin - 0.14 * step,
               border = ink, lwd = 0.6)
          segments(marker, origin - 0.45 * step, marker, level, col = ink, lwd = 1.2)
        } else {
          segments(marker, origin - 0.1 * step, marker, level, col = ink, lwd = 1.2)
        }
        lines(xx, yy, col = accent, lwd = 2.4)
        points(marker, level, pch = 21, bg = ink, col = "white", lwd = 1, cex = 1.25)
        label <- if (left) {
          sprintf("%g s     %.3f\u00B0C", rod$seconds, rod$reading)
        } else sprintf("%s     $%.2f", c("Expiry", "3 months", "1 year")[i], value)
        text(min(xx), origin + 1.65 * step, label, adj = 0, font = 2, col = ink)
        if (i == 3) {
          axis(1, at = seq(min(xx), max(xx), length.out = 5), cex.axis = 0.92,
               col = "#788793")
          mtext(if (left) "Position along the rod (cm)" else "Shifted log price",
                1, line = 1.55, cex = 0.85, col = ink)
        }
      }
    }
  })
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("metal-computer", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-processes-rod-readings ----
res_current_block <- "wiener-processes-rod-readings"
rod_readings <- local({
  sigma <- 0.30
  do.call(rbind, lapply(c(sigma, sigma / 2), function(vol) {
    r <- call_rod(years = 1, sigma = vol)
    data.frame(volatility = vol, D = vol^2 / 2, seconds = r$seconds,
               cm = r$probe, celsius = r$reading, premium = r$price)
  }))
})
res_capture("wiener-processes-rod-readings-output-01", { rod_readings })

## ---- particle-cloud ----
res_current_block <- "particle-cloud"
res_plot_begin("particle-cloud")
res_plot_observed <- withVisible({
  local({
    diffusivity <- 0.5
    n <- 2000L
    a <- particle_cloud(diffusivity, n)
    saved <- par(no.readonly = TRUE)
    on.exit(par(saved))
    par(mfrow = c(2, 3), mar = c(1.6, 2.35, 1.45, 0.5),
        oma = c(1.1, 1.2, 0.45, 0.25), family = "sans", las = 1,
        mgp = c(1.3, 0.37, 0), tcl = -0.16, cex = 0.78,
        fg = "#526676", col.axis = "#334658", bty = "l")
    ink <- "#172E43"
    accent <- "#AE3B12"
    span <- 4 * max(a$width)
    ticks <- pretty(c(-span, span), 4)
    for (j in 1:3) {
      plot(a$x[, j], a$y[, j], asp = 1, xaxs = "i", yaxs = "i", axes = FALSE,
           pch = 16, cex = 0.36, col = "#116B903C", xlab = "", ylab = "",
           xlim = c(-span, span), ylim = c(-span, span))
      axis(1, ticks)
      axis(2, ticks)
      title(main = paste(a$seconds[j], "s"), cex.main = 1.08, line = 0.25, col.main = ink)
      lines(a$track[1:(100 * a$seconds[j] + 1), ], col = accent, lwd = 1.35)
      points(a$x[1, j], a$y[1, j], pch = 21, col = "white", bg = ink, cex = 1.15)
      if (j == 1) mtext("Vertical position", 2, line = 1.55, las = 0, cex = 0.78)
    }
    grid <- seq(-span, span, length.out = 501)
    bins <- max(span, abs(a$x))
    for (j in 1:3) {
      h <- hist(a$x[, j], breaks = seq(-bins, bins, length.out = 49), plot = FALSE)
      plot(NA, xlim = c(-span, span), ylim = c(0, 0.46 / a$width[1]),
           xlab = "", ylab = "", axes = FALSE, xaxs = "i", yaxs = "i")
      rect(head(h$breaks, -1), 0, tail(h$breaks, -1), h$density,
           col = "#80BCCF", border = "white", lwd = 0.45)
      lines(grid, dnorm(grid, sd = a$width[j]), lwd = 2, col = ink)
      axis(1, ticks)
      axis(2, at = pretty(c(0, 0.4 / a$width[1]), 3))
      if (j == 1) mtext("Density", 2, line = 1.7, las = 0, cex = 0.78)
    }
    mtext("Horizontal position (micrometers)", 1, outer = TRUE, line = 0, cex = 0.78)
  })
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("particle-cloud", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- price-exposure ----
res_current_block <- "price-exposure"
res_plot_begin("price-exposure")
res_plot_observed <- withVisible({
  local({
    start <- 50
    base <- 100
    sigma <- 0.30
    p <- weekly_comparison(start, base, sigma = sigma)
    saved <- par(no.readonly = TRUE)
    on.exit(par(saved))
    par(mfrow = c(1, 2), mar = c(3.5, 3.55, 2.4, 0.8),
        oma = c(1.6, 0, 0, 0.2), family = "sans", las = 1,
        mgp = c(2.1, 0.52, 0), tcl = -0.18, cex = 0.82,
        fg = "#526676", col.axis = "#334658", bty = "l")
    colors <- c("#A33E15", "#12698C")
    prices <- seq(0, 1.5 * base, length.out = 151)
    sd <- sigma * prices / sqrt(52)
    plot(prices, sd, type = "n", xlab = "Current price (USD)",
         main = "A   One week of risk", ylab = "Standard deviation (USD)")
    abline(h = axTicks(2), col = "#D7DFE5")
    abline(v = base, col = "#7A8589", lty = 3)
    abline(h = sigma * base / sqrt(52), col = colors[1], lty = 2, lwd = 2.3)
    lines(prices, sd, col = colors[2], lwd = 2.5)
    points(base, sigma * base / sqrt(52), pch = 16, cex = 1.3)
    plot(p$week, p$fixed, ylim = range(p$fixed, p$proportional),
         type = "n", xlab = "Week", ylab = "Stock price (USD)",
         main = "B   The same ten shocks")
    abline(h = axTicks(2), col = "#D7DFE5")
    lines(p$week, p$fixed, type = "o", col = colors[1], lty = 2, pch = 1, lwd = 1.9)
    lines(p$week, p$proportional, type = "o", col = colors[2], pch = 16, lwd = 2)
    par(fig = c(0, 1, 0, 1), mar = rep(0, 4), oma = rep(0, 4), new = TRUE)
    plot.new()
    legend("bottom", c("Fixed dollar exposure", "Proportional exposure"),
           col = colors, pch = c(1, 16), lty = c(2, 1), lwd = 2, bty = "n", horiz = TRUE,
           cex = 0.83, inset = -0.01)
  })
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("price-exposure", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- four-profiles ----
res_current_block <- "four-profiles"
res_plot_begin("four-profiles")
res_plot_observed <- withVisible({
  local({
    sigma <- 0.30
    xi <- seq(-5, 5, length.out = 501)
    clocks <- c(0, 1, 3)
    curves <- lapply(clocks, function(h) four_profiles(xi, h, sigma))
    saved <- par(no.readonly = TRUE)
    on.exit(par(saved))
    par(mfrow = c(2, 2), mar = c(1.65, 3.55, 1.85, 0.68),
        oma = c(2.65, 0.1, 0.2, 0.3), family = "sans", las = 1, cex = 0.8,
        mgp = c(2.15, 0.44, 0), tcl = -0.18, bty = "l",
        fg = "#526676", col.axis = "#334658")
    colors <- c("#263D4A", "#147B94", "#B34419")
    labels <- c("A   Warm spot", "B   Brownian cloud",
                "C   Electron position", "D   Transformed call")
    units <- c("Degrees C", "Density", "Density", "USD at expiry")
    limits <- list(c(20, 62), c(0, 0.43), c(0, 0.43), c(0, 35))
    for (j in 1:4) {
      curves_j <- sapply(curves, function(p) p[[j]])
      plot(xi, curves_j[, 1], type = "n", ylim = range(limits[[j]], curves_j),
           xlab = "", ylab = units[j], xaxs = "i", yaxs = "i", xaxt = "n")
      axis(1, at = c(-5, -2.5, 0, 2.5, 5))
      abline(h = axTicks(2), v = 0, col = "#D7DFE5")
      title(main = labels[j], line = 0.35, cex.main = 1.06, col.main = "#172E43")
      matlines(xi, curves_j, col = colors, lty = c(3, 2, 1), lwd = c(2.4, 2, 2.1))
      points(rep(0, 3), curves_j[251, ], pch = 16, col = colors, xpd = NA)
    }
    mtext("Scaled position", 1, outer = TRUE, cex = 0.8, line = -0.1)
    par(fig = c(0, 1, 0, 1), mar = rep(0, 4), oma = rep(0, 4), new = TRUE)
    plot.new()
    legend("bottom", c("Start", "h = 1", "h = 3"), horiz = TRUE, lwd = 2.2,
           lty = c(3, 2, 1), col = colors, bty = "n", cex = 0.83, inset = -0.01)
  })
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("four-profiles", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- electron-interference ----
res_current_block <- "electron-interference"
res_plot_begin("electron-interference")
res_plot_observed <- withVisible({
  local({
    angle <- pi / 2
    f <- seq(0, 1, length.out = 501)
    saved <- par(no.readonly = TRUE)
    on.exit(par(saved))
    par(mfrow = c(1, 2), mar = c(3.5, 3.15, 2.1, 0.7), oma = c(1.7, 0, 0, 0.3),
        family = "sans", las = 1, cex = 0.82, mgp = c(1.95, 0.52, 0), tcl = -0.19,
        fg = "#526676", col.axis = "#334658", bty = "l")
    colors <- c("#12698C", "#A33E15", "#414F52")
    for (j in 1:2) {
      q <- ring_density(f, c(0, angle)[j])
      plot(f, q$positive, ylim = c(0, 2.12), xaxs = "i", yaxs = "i",
           xaxt = "n", xlab = "Fraction of a turn", ylab = "Density per turn", type = "n")
      title(main = c("A   Initial position", "B   After a phase shift")[j],
            cex.main = 1.08, line = 0.55)
      axis(1, at = (0:4) / 4, labels = c("0", "1/4", "1/2", "3/4", "1"))
      abline(v = (1:3)/4, col = "#D7DFE5")
      lines(f, q$mixture, lty = 3, lwd = 2.2, col = colors[3])
      lines(f, q$positive, lwd = 2.4, col = colors[1])
      lines(f, q$negative, lwd = 1.9, lty = 2, col = colors[2])
      if (j == 2) {
        points(c(0.25, 0.25), unlist(q[126, 1:2]), pch = 16, cex = 1.3,
               col = colors[1:2], xpd = NA)
      }
    }
    par(fig = c(0, 1, 0, 1), mar = rep(0, 4), oma = rep(0, 4), new = TRUE)
    plot.new()
    legend("bottom", c("Positive direction", "Negative direction", "Mixture"),
           horiz = TRUE, lty = c(1, 2, 3), lwd = 2.2, col = colors, bty = "n",
           cex = 0.83, inset = -0.01)
  })
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("electron-interference", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- wiener-processes-split-pricing ----
res_current_block <- "wiener-processes-split-pricing"
split_prices <- local({
  sigma <- 0.30
  elapsed <- c(0, 0.25, 0.50, 0.75, 1)
  do.call(rbind, lapply(elapsed, split_call, sigma = sigma))
})
res_capture("wiener-processes-split-pricing-output-01", { split_prices })

## ---- wiener-processes-common-volatility ----
res_current_block <- "wiener-processes-common-volatility"
common_vol <- local({
  # Same archived SPXW contracts, horizon and carry conventions as Chapter 19.
  fit <- spx_project_fit(res_module_dir)
  october <- 2L
  anchor <- 4450
  strikes <- c(anchor, 4425, 4175)
  quotes <- subset(fit$pairs, expiry == october)
  q <- quotes[match(strikes, quotes$strike), ]
  forward <- fit$series$forward[october]
  time <- fit$series$time[october]
  scale <- fit$series$discount[october] * forward
  x <- strikes / forward
  limits <- function(prices) mapply(spx_volatility, prices / scale, x, time)
  low <- limits(q$bid_1545_call)
  high <- limits(q$ask_1545_call)
  data.frame(strike = strikes, bid = q$bid_1545_call, ask = q$ask_1545_call,
             vol_bid = low, vol_ask = high,
             model_low = scale * spx_normalized_call(x, time, low[1]),
             model_high = scale * spx_normalized_call(x, time, high[1]))
})
res_capture("wiener-processes-common-volatility-output-01", { common_vol })
