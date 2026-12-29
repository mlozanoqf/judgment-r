## ---- if-payoffs-block-00 ----
res_current_block <- "if-payoffs-block-00"
K = 75
# Strike and the later stock/covered-call/short-call break-even prices.
ST.seq <- sort(unique(c(seq(0, 150, length.out = 150), K, 65 - 5, 65, K + 5)))
cl <- pmax(ST.seq - K, 0) # long call payoff.
pl <- pmax(K - ST.seq, 0) # long put payoff.
cs <- pmin(K - ST.seq, 0) # short call payoff.
ps <- pmin(ST.seq - K, 0) # short put payoff.

## ---- fig-if-payoffs-poeop ----
res_current_block <- "fig-if-payoffs-poeop"
res_plot_begin("fig-if-payoffs-poeop")
res_plot_observed <- withVisible({
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
par(mfrow = c(2, 2), mai = c(0.7, 0.4, 0.4, 0.4))
par(pty = "s")
plot(ST.seq, cl, type = "l", ylim = c(0, 150), lwd = 4,
     ylab = "Payoff", xlab = "")
legend("topleft", legend = c("Long call"),
       bg = "white", bty = "n")
par(pty = "s")
plot(ST.seq, pl, type = "l", ylim = c(0, 150), lwd = 4,
     ylab = "", xlab = "")
legend("topleft", legend = c("Long put"),
       bg = "white", bty = "n")
par(pty = "s")
plot(ST.seq, cs, type = "l", ylim = c(-150, 0), lwd = 4,
     ylab = "Payoff", xlab = expression(paste(S[T])))
legend("bottomleft", legend = c("Short call"),
       bg = "white", bty = "n")
par(pty = "s")
plot(ST.seq, ps, type = "l", ylim = c(-150, 0), lwd = 4,
     ylab = "", xlab = expression(paste(S[T])))
legend("bottomleft", legend = c("Short put"),
       bg = "white", bty = "n")

})
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-payoffs-poeop", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-payoffs-lassp ----
res_current_block <- "fig-if-payoffs-lassp"
res_plot_begin("fig-if-payoffs-lassp")
res_plot_observed <- withVisible({
S0 = 75
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
par(pty = "s")
par(mfrow = c(1, 2), oma = c(0, 0, 2, 0))
par(pty = "s")
plot(ST.seq, ST.seq-S0, type = "l", ylab = "Profit", main = "Long stock",
     xlab = expression(paste(S[T])), lwd = 4, col = "blue", 
     ylim = c(-75, 75))
abline(h = 0, lty = 2)
abline(v = 0, lty = 2)
par(pty = "s")
plot(ST.seq, S0-ST.seq, type = "l", ylab = "", main = "Short stock",
     xlab = expression(paste(S[T])), lwd = 4, col = "red", 
     ylim = c(-75, 75))
abline(h = 0, lty = 2)
abline(v = 0, lty = 2)

})
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-payoffs-lassp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-payoffs-laszcbp ----
res_current_block <- "fig-if-payoffs-laszcbp"
res_plot_begin("fig-if-payoffs-laszcbp")
res_plot_observed <- withVisible({
K = 75
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
par(pty = "s")
par(mfrow = c(1, 2), oma = c(0, 0, 2, 0))
par(pty = "s")
plot(ST.seq, rep(K, length(ST.seq)), type = "l", ylab = "Payoff", main = "Long bond",
     xlab = expression(paste(S[T])), lwd = 4, col = "blue", 
     ylim = c(0, 150))
abline(h = 0, lty = 2)
abline(v = 0, lty = 2)
par(pty = "s")
plot(ST.seq, rep(-K, length(ST.seq)), type = "l", ylab = "", main = "Short bond",
     xlab = expression(paste(S[T])), lwd = 4, col = "red", 
     ylim = c(-150, 0))
abline(h = 0, lty = 2)
abline(v = 0, lty = 2)

})
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-payoffs-laszcbp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-payoffs-hf1pdassp ----
res_current_block <- "fig-if-payoffs-hf1pdassp"
res_plot_begin("fig-if-payoffs-hf1pdassp")
res_plot_observed <- withVisible({
S0 = 65
Sl <- ST.seq - S0
cs.pr <- pmin(K - ST.seq, 0) + 5
ans <- cs.pr + Sl
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  plot(ST.seq, ans, type = "l", ylim = range(ans, Sl, cs.pr),
       lwd = 2.5, col = "red", xlab = expression(S[T]), ylab = "Profit")
  lines(ST.seq, Sl, lty = 2, lwd = 2, col = "orange")
  lines(ST.seq, cs.pr, lty = 2, lwd = 2, col = "blue")
  abline(h = 0, col = "grey70")
  abline(v = c(65, 75, 80), lty = 2, col = "grey70")
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA,
         legend = c("Short call profit", "Stock profit", "Covered call profit"),
         col = c("blue", "orange", "red"), lty = c(2, 2, 1), lwd = 2,
         ncol = 3, cex = .75, bty = "n")
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-payoffs-hf1pdassp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-payoffs-hf1pdzassp ----
res_current_block <- "fig-if-payoffs-hf1pdzassp"
res_plot_begin("fig-if-payoffs-hf1pdzassp")
res_plot_observed <- withVisible({
S0 = 65
c_price = 5
Sl <- ST.seq - S0
cs.pr <- pmin(K - ST.seq, 0) + c_price
ans <- cs.pr + Sl
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
par(pty = "s")
plot(ST.seq, ans, type = "l", ylim = c(-5, 15), xlim = c(60, 80),
     lwd = 4, col = "red",
     xlab = expression(paste(S[T])), 
     ylab = "Profit")
lines(ST.seq, Sl, lwd = 4, col = "orange")
lines(ST.seq, cs.pr, lwd = 4, col = "blue")
abline(v = 0)
abline(h = 0)
abline(v = 65, lty = 2, col = "grey")
abline(v = 75, lty = 2, col = "grey")
abline(v = 80, lty = 2, col = "grey")
points(S0 - c_price, 0, cex = 1.55, col = "red", lwd = 1.6)
points(K, K - S0 + c_price, cex = 1.55, col = "red", lwd = 1.6, pch = 0)
points(K + c_price, 0, cex = 1.55, col = "blue", lwd = 1.6)
points(K, c_price, cex = 1.55, col = "blue", lwd = 1.6, pch = 0)
points(S0, 0, cex = 1.55, col = "orange", lwd = 1.6)
points(K, K - S0, cex = 1.55, col = "orange", lwd = 1.6, pch = 0)
points(K, 0, cex = 1.55, lwd = 1.6)

})
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-payoffs-hf1pdzassp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-payoffs-hf1pd ----
res_current_block <- "fig-if-payoffs-hf1pd"
res_plot_begin("fig-if-payoffs-hf1pd")
res_plot_observed <- withVisible({
S0 = K
Sl <- ST.seq - S0
cs.pr <- pmin(K - ST.seq, 0)
ans <- cs.pr + Sl
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
plot(ST.seq, ans, type = "l", ylim = c(-75, 75), lwd = 5, col = "red",
     xlab = expression(paste(S[T])), 
     ylab = "Payoff")
lines(ST.seq, Sl, lty = 2, lwd = 2, col = "orange")
lines(ST.seq, cs.pr, lty = 2, lwd = 2, col = "blue")
abline(v = 0, lty = 2)
abline(h = 0, lty = 2)
legend(x = grconvertX(0.5, "ndc", "user"),
       y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA,
       legend = c("Short call", "Stock leg net of K", "Short put"),
       col = c("blue", "orange", "red"), lty = c(2, 2, 1), 
       lwd = 2, bty = "n", ncol = 3, cex = .8)

})
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-payoffs-hf1pd", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value
