## ---- if-option-properties-block-01 ----
res_current_block <- "if-option-properties-block-01"
c <- c.bs(50, 50, 0.05, 1, 0.3)
p <- p.bs(50, 50, 0.05, 1, 0.3)
res_capture("if-option-properties-block-01-output-07", {
data.frame("Black-Scholes call" = c, "Black-Scholes put" = p)

})

## ---- if-option-properties-block-02 ----
res_current_block <- "if-option-properties-block-02"
K <- 50
rf <- 0.05
TT <- 1
sigma <- 0.3
S0 <- 50
S0.seq <- sort(unique(c(seq(0, 100, length.out = 50), K, K * exp(-rf * TT))))
c.S0 <- mapply(c.bs, S0.seq, K, rf, TT, sigma)
p.S0 <- mapply(p.bs, S0.seq, K, rf, TT, sigma)

## ---- fig-if-option-properties-cpaafos ----
res_current_block <- "fig-if-option-properties-cpaafos"
res_plot_begin("fig-if-option-properties-cpaafos")
res_plot_observed <- withVisible({
plot(S0.seq, c.S0, type = "l", lwd = 4, xlab = expression(paste(S[0])),
     ylab = "Call option price, c")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-cpaafos", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-ppaafos ----
res_current_block <- "fig-if-option-properties-ppaafos"
res_plot_begin("fig-if-option-properties-ppaafos")
res_plot_observed <- withVisible({
plot(S0.seq, p.S0, type = "l", lwd = 4, xlab = expression(paste(S[0])),
     ylab = "Put option price, p")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-ppaafos", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-cappaafosz ----
res_current_block <- "fig-if-option-properties-cappaafosz"
res_plot_begin("fig-if-option-properties-cappaafosz")
res_plot_observed <- withVisible({
S0.star <- K * exp(-rf * TT)
c.S0.star <- mapply(c.bs, S0.star, K, rf, TT, sigma)
plot(S0.seq, c.S0, type = "l", lwd = 4, col = "blue", ylim = c(4, 8),
     xlab = expression(paste(S[0])), ylab = "Option theoretical price",
     xlim = c(40, 55))
lines(S0.seq, p.S0, lwd = 4, col = "red")
abline(v = S0.star, lty = 2)
abline(h = c.S0.star, lty = 2)
abline(h = c, lty = 2, col = "blue")
abline(h = p, lty = 2, col = "red")
abline(v = S0, lty = 2)
points(S0, c, pch = 19, col = "blue", cex = 3)
points(S0, p, pch = 19, col = "red", cex = 3)
points(S0.star, c.S0.star, pch = 19, cex = 3)
legend("topleft", legend = c("Call", "Put"),
       col = c("blue", "red"), lwd = 3, bg = "white")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-cappaafosz", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-ovaafosiob ----
res_current_block <- "fig-if-option-properties-ovaafosiob"
res_plot_begin("fig-if-option-properties-ovaafosiob")
res_plot_observed <- withVisible({
lb.put <- pmax(K * exp(-rf * TT) - S0.seq, 0)
lb.call <- pmax(S0.seq - K * exp(-rf * TT), 0)
line.star <- S0.star * 2
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
par(pty = "s")
plot(S0.seq, c.S0, type = "l", lwd = 3, col = "blue", ylim = c(0, 100),
     xlab = expression(paste(S[0])), ylab = "Call (blue), put (red)")
lines(S0.seq, p.S0, lwd = 3, col = "red")
abline(v = S0.star, lty = 2)
abline(v = 0, lty = 2)
abline(v = line.star, lty = 2, col = "green")
abline(h = line.star, lty = 2, col = "green")
abline(h = K * exp(-rf * TT), lwd = 2, col = "red", lty = 2)
lines(S0.seq, lb.put, lwd = 2, col = "red", lty = 2)
lines(S0.seq, S0.seq, lwd = 2, col = "blue", lty = 2)
lines(S0.seq, lb.call, lwd = 2, col = "blue", lty = 2)

})
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-ovaafosiob", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-capobgiotp ----
res_current_block <- "fig-if-option-properties-capobgiotp"
res_plot_begin("fig-if-option-properties-capobgiotp")
res_plot_observed <- withVisible({
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
par(pty = "s")
plot(S0.seq, lb.put, type = "l", lwd = 2, col = "red",  ylim = c(0, 100),
     xlab = expression(paste(S[0])), ylab = "Call (blue), put (red)")
abline(v = S0.star, lty = 2)
abline(v = 0, lty = 2)
abline(v = line.star, lty = 2)
abline(h = line.star, lty = 2)
abline(h = S0.star, lwd = 2, col = "red")
lines(S0.seq, S0.seq, lwd = 2, col = "blue")
lines(S0.seq, lb.call, lwd = 2, col = "blue")
text(S0.star / 2, (S0.star + (S0.star / 2)), "1")
text(60, 80, "2")
text(80, 60, "3")
text(10, 20, "4")
text(25, 35, "5")
text(25, 10, "6")
text(40, 20, "7")
text(60, 35, "8")
text(80, 20, "9")

})
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-capobgiotp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-cocasasitrob ----
res_current_block <- "fig-if-option-properties-cocasasitrob"
res_plot_begin("fig-if-option-properties-cocasasitrob")
res_plot_observed <- withVisible({
c.S0.s1 <- mapply(c.bs, S0.seq, K, rf, TT, sigma)
c.S0.s5 <- mapply(c.bs, S0.seq, K, rf, TT, sigma * 5)
c.S0.s15 <- mapply(c.bs, S0.seq, K, rf, TT, sigma * 15)

local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  limits <- range(0, c.S0.s1, c.S0.s5, c.S0.s15, S0.seq)
  plot(S0.seq, c.S0.s1, type = "l", lwd = 2.5, ylim = limits,
       xlab = expression(S[0]), ylab = "Call option price")
  lines(S0.seq, c.S0.s5, col = "#165A96", lwd = 2.5)
  lines(S0.seq, c.S0.s15, col = "#C55616", lwd = 2.5)
  lines(S0.seq, lb.call, lty = 2, lwd = 1.5)
  lines(S0.seq, S0.seq, lty = 2, lwd = 1.5)
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, ncol = 2, bty = "n",
         legend = c("Volatility 0.3", "Volatility 1.5", "Volatility 4.5", "No-arbitrage bounds"),
         col = c("black", "#165A96", "#C55616", "black"), lty = c(1, 1, 1, 2), lwd = 2, cex = 0.8)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-cocasasitrob", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-pocaasasittrob ----
res_current_block <- "fig-if-option-properties-pocaasasittrob"
res_plot_begin("fig-if-option-properties-pocaasasittrob")
res_plot_observed <- withVisible({
p.S0.s1 <- mapply(p.bs, S0.seq, K, rf, TT, sigma)
p.S0.s5 <- mapply(p.bs, S0.seq, K, rf, TT, sigma * 5)
p.S0.s15 <- mapply(p.bs, S0.seq, K, rf, TT, sigma * 15)

local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  limits <- range(0, p.S0.s1, p.S0.s5, p.S0.s15, rep(S0.star, length(S0.seq)))
  plot(S0.seq, p.S0.s1, type = "l", lwd = 2.5, ylim = limits,
       xlab = expression(S[0]), ylab = "Put option price")
  lines(S0.seq, p.S0.s5, col = "#165A96", lwd = 2.5)
  lines(S0.seq, p.S0.s15, col = "#C55616", lwd = 2.5)
  lines(S0.seq, lb.put, lty = 2, lwd = 1.5)
  lines(S0.seq, rep(S0.star, length(S0.seq)), lty = 2, lwd = 1.5)
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, ncol = 2, bty = "n",
         legend = c("Volatility 0.3", "Volatility 1.5", "Volatility 4.5", "No-arbitrage bounds"),
         col = c("black", "#165A96", "#C55616", "black"), lty = c(1, 1, 1, 2), lwd = 2, cex = 0.8)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-pocaasasittrob", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-pocaasasittrobz ----
res_current_block <- "fig-if-option-properties-pocaasasittrobz"
res_plot_begin("fig-if-option-properties-pocaasasittrobz")
res_plot_observed <- withVisible({
put_zoom <- local({
  stock <- seq(0, 1, length.out = 201)
  data.frame(Stock = stock, Vol15 = p.bs(stock, K, rf, TT, sigma * 5),
    Vol45 = p.bs(stock, K, rf, TT, sigma * 15),
    Lower = pmax(K * exp(-rf * TT) - stock, 0), Upper = K * exp(-rf * TT))
})
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  plot(put_zoom$Stock, put_zoom$Vol15, type = "l", col = "#165A96", lwd = 2.5,
       ylim = range(put_zoom[-1]), xlab = expression(S[0]), ylab = "Put option price")
  lines(put_zoom$Stock, put_zoom$Vol45, col = "#C55616", lwd = 2.5)
  lines(put_zoom$Stock, put_zoom$Lower, lty = 2, lwd = 1.5)
  lines(put_zoom$Stock, put_zoom$Upper, lty = 3, lwd = 1.5)
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, ncol = 2, bty = "n",
         c("Volatility 1.5", "Volatility 4.5", "Lower bound", "Upper bound"),
         col = c("#165A96", "#C55616", "black", "black"), lty = c(1, 1, 2, 3), lwd = 2, cex = 0.8)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-pocaasasittrobz", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-cvasakcapv ----
res_current_block <- "fig-if-option-properties-cvasakcapv"
res_plot_begin("fig-if-option-properties-cvasakcapv")
res_plot_observed <- withVisible({
K.seq <- S0.seq
c.S0.s <- matrix(0, nrow = length(S0.seq), ncol = length(K.seq))
for(i in seq_along(S0.seq)){
  for(j in seq_along(K.seq)){
    c.S0.s[i, j] <- c.bs(S0.seq[i], K.seq[j], rf, TT, sigma) } }
c.S0.s.plot <- persp(S0.seq, K.seq, c.S0.s, xlab = "", ylab = "", zlab = "",
  theta = -60, phi = 10, expand = 0.5, col = "orange",
  border = adjustcolor("grey20", alpha.f = 0.55),
  shade = 0.2, ticktype = "detailed", cex.axis = 0.84)
mtext("Strike", side = 1, line = 1.1, adj = 0.19)
mtext("Stock price", side = 1, line = 1.1, adj = 0.86)
mtext("Call price", side = 2, line = 1.2)
points(trans3d(S0, K, c, c.S0.s.plot), cex = 2, pch = 19, col = "blue")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-cvasakcapv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-cvasakcacv ----
res_current_block <- "fig-if-option-properties-cvasakcacv"
res_plot_begin("fig-if-option-properties-cvasakcacv")
res_plot_observed <- withVisible({
contour(S0.seq, K.seq, c.S0.s, xlab = expression(paste(S[0])),
        ylab = "K", lwd = 2, nlevels = 20)
points(S0, K, pch = 19, col = "blue", cex = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-cvasakcacv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-cvasakcaiv ----
res_current_block <- "fig-if-option-properties-cvasakcaiv"
res_plot_begin("fig-if-option-properties-cvasakcaiv")
res_plot_observed <- withVisible({
# Plotly z rows correspond to y; the price matrix stores S0 by row.
plot_ly(type = "surface" , x = S0.seq, y = K.seq , z = t(c.S0.s) ) |>
layout(scene = list(xaxis = list(title = "Stock price"),
                    yaxis = list(title = "K"),
                    zaxis = list(title = "Call price")))  |>
hide_colorbar()

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-cvasakcaiv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-epatitmh ----
res_current_block <- "fig-if-option-properties-epatitmh"
res_plot_begin("fig-if-option-properties-epatitmh")
res_plot_observed <- withVisible({
TT.seq <- seq(from = 1, to = 25, length.out = 50)
p.TT <- mapply(p.bs, S0, K, rf, TT.seq, sigma)
plot(TT.seq, p.TT, type = "l", lwd = 4, ylab = "Put value", xlab = "T")
points(TT, p, col = "red", cex = 2, pch = 19)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-epatitmh", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-block-15 ----
res_current_block <- "fig-if-option-properties-block-15"
res_plot_begin("fig-if-option-properties-block-15")
res_plot_observed <- withVisible({
TT.seq <- seq(from = 1, to = 25, length.out = 50)
p1.TT <- mapply(p1.bs, S0, K, rf, TT.seq, sigma)
p2.TT <- mapply(p2.bs, S0, K, rf, TT.seq, sigma)
plot(TT.seq, p.TT, type = "l", lwd = 4, ylab = "Put value", xlab = "T",
     ylim = c(-20, 25))
lines(TT.seq, p1.TT, col = "blue")
lines(TT.seq, p2.TT, col = "red")
points(TT, p, col = "red", cex = 2, pch = 19)
legend("topright", c("Put = strike term - stock term",
                     "Discounted-strike term", "Stock term"),
       col = c("black", "blue", "red"), lty = 1,
       lwd = c(4, 1, 1), bty = "n", cex = 0.65)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-block-15", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-epvasatcap ----
res_current_block <- "fig-if-option-properties-epvasatcap"
res_plot_begin("fig-if-option-properties-epvasatcap")
res_plot_observed <- withVisible({
p.S0.T <- matrix(0, nrow = length(S0.seq), ncol = length(TT.seq))
for(i in seq_along(S0.seq)) {
  for(j in seq_along(TT.seq)) {
    p.S0.T[i, j] <- p.bs(S0.seq[i], K, rf, TT.seq[j], sigma) } }
p.S0.T.plot <- persp(S0.seq, TT.seq, p.S0.T, xlab = "", ylab = "", zlab = "",
  theta = 330, phi = 10, expand = 0.5, col = "orange",
  border = adjustcolor("grey20", alpha.f = 0.55),
  shade = 0.2, ticktype = "detailed", cex.axis = 0.84)
mtext("Maturity (years)", side = 1, line = 1.1, adj = 0.12)
mtext("Stock price", side = 1, line = 1.1, adj = 0.86)
mtext("Put price", side = 2, line = 1.2)
points(trans3d(S0, TT, p, p.S0.T.plot), cex = 2, pch = 19, col = "blue")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-epvasatcap", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-pvasatcacvothp ----
res_current_block <- "fig-if-option-properties-pvasatcacvothp"
res_plot_begin("fig-if-option-properties-pvasatcacvothp")
res_plot_observed <- withVisible({
contour(S0.seq, TT.seq, p.S0.T, xlab = expression(paste(S[0])),
        ylab = "T", lwd = 2, nlevels = 40, drawlabels = TRUE)
points(S0, TT, pch = 19, col = "blue", cex = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-pvasatcacvothp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-pvasatcaiv ----
res_current_block <- "fig-if-option-properties-pvasatcaiv"
res_plot_begin("fig-if-option-properties-pvasatcaiv")
res_plot_observed <- withVisible({
# Plotly z rows correspond to y; the price matrix stores S0 by row.
plot_ly(type = "surface" , x = S0.seq, y = TT.seq , z = t(p.S0.T) ) |>
layout(scene = list(xaxis = list(title = "Stock price"),
                    yaxis = list(title = "T"),
                    zaxis = list(title = "Put price")))  |>
hide_colorbar()

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-pvasatcaiv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- if-option-properties-block-19 ----
res_current_block <- "if-option-properties-block-19"
ST.seq <- sort(unique(c(seq(0, 150, length.out = 50), K)))
cT <- pmax(ST.seq - K, 0) # call payoff.
pT <- pmax(K - ST.seq, 0) # put payoff.
BT <- rep(K, length(ST.seq)) # bond payoff (at maturity).
pc <- pmax(ST.seq, K) # this will be important.

## ---- fig-if-option-properties-paacptpcp ----
res_current_block <- "fig-if-option-properties-paacptpcp"
res_plot_begin("fig-if-option-properties-paacptpcp")
res_plot_observed <- withVisible({
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 2), mar = c(7.6, 3.9, 1.3, 0.9), cex = 0.95)
  par(pty = "m")
plot(ST.seq, cT, type = "l", ylab = "Payoff",
     xlab = expression(paste(S[T])), lwd = 2,
     lty = 2, col = "blue", ylim = c(0, 150))
lines(ST.seq, (cT + BT), lwd = 6)
lines(ST.seq, BT, lwd = 2, lty = 2, col = "red")
legend(grconvertX(0.5, "nfc", "user"), grconvertY(0.035, "nfc", "user"),
       legend = c("Call option", "Zero coupon bond", "Total (Portfolio A)"),
       col = c("blue", "red", "black"), lwd = 2, lty = c(2, 2, 1),
       xjust = 0.5, yjust = 0, xpd = NA, bty = "n", cex = 0.78)
plot(ST.seq, (pT + ST.seq), lwd = 6, type = "l", ylab = "",
     xlab = expression(paste(S[T])), ylim = c(0, 150))
lines(ST.seq, ST.seq, lwd = 2, lty = 2, col = "orange")
lines(ST.seq, pT, lwd = 2, lty = 2, col = "purple")
legend(grconvertX(0.5, "nfc", "user"), grconvertY(0.035, "nfc", "user"),
       legend = c("Put option", "Share", "Total (Portfolio C)"),
       col = c("purple", "orange", "black"), lwd = 2, lty = c(2, 2, 1),
       xjust = 0.5, yjust = 0, xpd = NA, bty = "n", cex = 0.78)

})
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-paacptpcp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-paacp ----
res_current_block <- "fig-if-option-properties-paacp"
res_plot_begin("fig-if-option-properties-paacp")
res_plot_observed <- withVisible({
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
par(pty = "s")
plot(ST.seq, pc, type = "l", ylab = "Payoff",
     xlab = expression(paste(S[T])), lwd = 5, ylim = c(0, 150))

})
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-paacp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-asss ----
res_current_block <- "fig-if-option-properties-asss"
res_plot_begin("fig-if-option-properties-asss")
res_plot_observed <- withVisible({

local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  plot(ST.seq, cT + BT - pT, type = "l", lwd = 4, col = "#C55616",
       ylim = range(cT + BT - pT, cT, BT, -pT),
       xlab = expression(S[T]), ylab = "Terminal payoff")
  lines(ST.seq, cT, col = "#165A96", lty = 2, lwd = 2)
  lines(ST.seq, BT, col = "#6C3C8C", lty = 3, lwd = 2)
  lines(ST.seq, -pT, col = "#32805A", lty = 4, lwd = 2)
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, ncol = 2, bty = "n",
         c("Call", "Bond", "Short put", "Synthetic stock"),
         col = c("#165A96", "#6C3C8C", "#32805A", "#C55616"), lty = c(2, 3, 4, 1), lwd = 2, cex = 0.8)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-asss", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-asbk ----
res_current_block <- "fig-if-option-properties-asbk"
res_plot_begin("fig-if-option-properties-asbk")
res_plot_observed <- withVisible({

local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
  plot(ST.seq, -cT + ST.seq + pT, type = "l", lwd = 4, col = "#C55616",
       ylim = range(-cT + ST.seq + pT, -cT, ST.seq, pT),
       xlab = expression(S[T]), ylab = "Terminal payoff")
  lines(ST.seq, -cT, col = "#165A96", lty = 2, lwd = 2)
  lines(ST.seq, ST.seq, col = "#6C3C8C", lty = 3, lwd = 2)
  lines(ST.seq, pT, col = "#32805A", lty = 4, lwd = 2)
  legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, ncol = 2, bty = "n",
         c("Short call", "Stock", "Put", "Synthetic bond"),
         col = c("#165A96", "#6C3C8C", "#32805A", "#C55616"), lty = c(2, 3, 4, 1), lwd = 2, cex = 0.8)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-asbk", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- if-option-properties-block-37 ----
res_current_block <- "if-option-properties-block-37"
rnp <- (exp(0.12*(3/12))-0.9)/(1.1-0.9)
res_capture("if-option-properties-block-37-output-02", {
rnp

})

## ---- if-option-properties-block-38 ----
res_current_block <- "if-option-properties-block-38"
option_T <- rnp * 1 + (1 - rnp) * 0
res_capture("if-option-properties-block-38-output-01", {
option_T

})

## ---- if-option-properties-block-39 ----
res_current_block <- "if-option-properties-block-39"
option_0 <- option_T * exp(-0.12*(3/12))
res_capture("if-option-properties-block-39-output-01", {
option_0

})

## ---- if-option-properties-block-40 ----
res_current_block <- "if-option-properties-block-40"
p.real <- (exp(0.16*(3/12))-0.9)/(1.1-0.9)
res_capture("if-option-properties-block-40-output-02", {
p.real

})

## ---- if-option-properties-block-41 ----
res_current_block <- "if-option-properties-block-41"
option_T_real <- p.real*1 + (1-p.real)*0
res_capture("if-option-properties-block-41-output-01", {
option_T_real

})

## ---- if-option-properties-block-42 ----
res_current_block <- "if-option-properties-block-42"
option.df <- -log(option_0/option_T_real)*(12/3)
res_capture("if-option-properties-block-42-output-01", {
option.df

})

## ---- if-option-properties-block-43 ----
res_current_block <- "if-option-properties-block-43"

## ---- if-option-properties-block-44 ----
res_current_block <- "if-option-properties-block-44"
res_capture("if-option-properties-block-44-output-00", {
option.df.fun(0.12)

})
res_capture("if-option-properties-block-44-output-01", {
option.df.fun(0.16)

})

## ---- fig-if-option-properties-rpbp ----
res_current_block <- "fig-if-option-properties-rpbp"
res_plot_begin("fig-if-option-properties-rpbp")
res_plot_observed <- withVisible({
r.seq <- seq(0.11, 0.17, 0.001)
df <- mapply(option.df.fun, r.seq)
plot(r.seq, df, type = "l", lwd = 5,
     xlab = "Assumed annual stock growth rate",
     ylab = "Annual option rate implied by mean payoff")
points(0.12, 0.12, pch = 19, col = "blue", cex = 3)
points(0.16, 0.4255688, pch = 19, col = "red", cex = 3)
abline(v = 0.12, lty = 2, col = "blue", lwd = 2)
abline(h = option.df.fun(0.12), lty = 2, col = "blue", lwd = 2)
abline(v = 0.16, lty = 2, col = "red", lwd = 2)
abline(h = option.df.fun(0.16), lty = 2, col = "red", lwd = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-rpbp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value


## ---- if-option-properties-block-25 ----
res_current_block <- "if-option-properties-block-25"

## ---- if-option-properties-block-26 ----
res_current_block <- "if-option-properties-block-26"
b1t <- bin(S0, K, sigma, TT, rf, 1)
b4t <- bin(S0, K, sigma, TT, rf, 4)
b20t <- bin(S0, K, sigma, TT, rf, 20)
b50t <- bin(S0, K, sigma, TT, rf, 50)
b200t <- bin(S0, K, sigma, TT, rf, 200)
b500t <- bin(S0, K, sigma, TT, rf, 500)

## ---- if-option-properties-block-27 ----
res_current_block <- "if-option-properties-block-27"
Black.Scholes <- data.frame(c.eu = c, p.eu = p, c.am = NA, p.am = NA)
bin.bs <- rbind("Binomial (1 step)" = b1t, "Binomial (4 steps)" = b4t,
                "Binomial (20 steps)" = b20t, "Binomial (50 steps)" = b50t,
                "Binomial (200 steps)" = b200t,
                "Binomial (500 steps)" = b500t,
                "Black-Scholes" = Black.Scholes)
res_capture("if-option-properties-block-27-output-02", {
bin.bs

})

## ---- if-option-properties-block-28 ----
res_current_block <- "if-option-properties-block-28"
b1 <- mapply(bin, S0.seq, K, sigma, TT, rf, 1)
b2 <- mapply(bin, S0.seq, K, sigma, TT, rf, 2)
b3 <- mapply(bin, S0.seq, K, sigma, TT, rf, 3)
b4 <- mapply(bin, S0.seq, K, sigma, TT, rf, 4)
b20 <- mapply(bin, S0.seq, K, sigma, TT, rf, 20)

## ---- fig-if-option-properties-osbabsc ----
res_current_block <- "fig-if-option-properties-osbabsc"
res_plot_begin("fig-if-option-properties-osbabsc")
res_plot_observed <- withVisible({
plot(S0.seq, b1[1, ], type = "l", col = "red", lwd = 5,
     xlab = expression(paste(S[0])), ylab = "European call")
lines(S0.seq, c.S0.s1, col = "black", lwd = 5)
legend("topleft", legend = c("1 step binomial", "Black-Scholes"),
       col = c("red", "black"), lwd = 2, bg = "white")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-osbabsc", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-babscaazv ----
res_current_block <- "fig-if-option-properties-babscaazv"
res_plot_begin("fig-if-option-properties-babscaazv")
res_plot_observed <- withVisible({

local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
  par(mfrow = c(1, 1), mar = c(6.8, 4.3, 1.1, 1.0))
plot(S0.seq, b1[1,], type = "l", ylim = c(0, 4), xlim = c(30, 45),
     col = "green", lwd = 2, xlab = expression(paste(S[0])),
     ylab = "European call")
lines(S0.seq, b2[1,], col = "purple", lwd = 2)
lines(S0.seq, b3[1,], col = "orange", lwd = 2)
lines(S0.seq, b4[1,], col = "red", lwd = 2)
lines(S0.seq, b20[1,], col = "#165A96", lty = 2, lwd = 3)
lines(S0.seq, c.S0.s1, col = "black", lty = 1, lwd = 2)
legend(x = grconvertX(0.5, "ndc", "user"),
         y = grconvertY(0.025, "ndc", "user"), xjust = 0.5, yjust = 0, xpd = NA, ncol = 3, bty = "n",
       legend = c("1 step", "2 steps", "3 steps", "4 steps", "20 steps", "Black-Scholes"),
       col = c("green4", "purple", "orange", "red", "#165A96", "black"),
       lty = c(1, 1, 1, 1, 2, 1), lwd = c(2, 2, 2, 2, 3, 2), cex = .75)
})

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-babscaazv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-babscapv ----
res_current_block <- "fig-if-option-properties-babscapv"
res_plot_begin("fig-if-option-properties-babscapv")
res_plot_observed <- withVisible({
local({
  saved_par <- par(no.readonly = TRUE)
  on.exit({
    par(saved_par)
    par(cex = saved_par$cex, mex = saved_par$mex)
  })
par(mfrow = c(2, 2), mai = c(0.7, 0.4, 0.4, 0.4))
par(pty = "s")
plot(S0.seq, c.S0.s1, type = "l", ylim = c(0, 4), xlim = c(30, 45),
     col = "black", lwd = 6, xlab = "", ylab = "European call")
lines(S0.seq, b2[1,], col = "purple", lwd = 2)
legend("topleft", legend = c("2-steps"),
       bg = "white", bty = "n")
par(pty = "s")
plot(S0.seq, c.S0.s1, type = "l", ylim = c(0, 4), xlim = c(30, 45),
     col = "black", lwd = 6, xlab = "", ylab = "")
lines(S0.seq, b3[1,], col = "orange", lwd = 2)
legend("topleft", legend = c("3-steps"),
       bg = "white", bty = "n")
par(pty = "s")
plot(S0.seq, c.S0.s1, type = "l", ylim = c(0, 4), xlim = c(30, 45),
     col = "black", lwd = 6, xlab = expression(paste(S[0])),
     ylab = "European call")
lines(S0.seq, b4[1,], col = "red", lwd = 2)
legend("topleft", legend = c("4-steps"), bg = "white", bty = "n")
par(pty = "s")
plot(S0.seq, c.S0.s1, type = "l", ylim = c(0, 4), xlim = c(30, 45),
     col = "black", lwd = 6, xlab = expression(paste(S[0])), ylab = "")
lines(S0.seq, b20[1,], col = "#165A96", lty = 2, lwd = 3)
legend("topleft", legend = c("20 steps"), col = "#165A96", lty = 2, lwd = 3,
       bg = "white", bty = "n", cex = .7, seg.len = 1.2, x.intersp = .6)

})
})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-babscapv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- if-option-properties-block-32 ----
res_current_block <- "if-option-properties-block-32"
S.paths <- res_helper_32_1
Spaths <- S.paths(50, 0.3, 1, 10)
colnames(Spaths) <- c(0, cumsum(rep(1/10, 10)))
res_capture("if-option-properties-block-32-output-06", {
round(Spaths, 2)

})

## ---- if-option-properties-block-33 ----
res_current_block <- "if-option-properties-block-33"
S.paths <- res_helper_33_0
Spaths <- S.paths(50, 0.3, 1, 10)
colnames(Spaths) <- round(c(0, cumsum(rep(1/10, 10))), 2)
res_capture("if-option-properties-block-33-output-05", {
round(Spaths, 2)

})

## ---- fig-if-option-properties-sbpfsts ----
res_current_block <- "fig-if-option-properties-sbpfsts"
res_plot_begin("fig-if-option-properties-sbpfsts")
res_plot_observed <- withVisible({
nona <- ! is.na(Spaths)
bin_paths <- data.frame(st = rep(1:11, 1:11)/10-0.1, pa = Spaths[nona])
plot(bin_paths$st, bin_paths$pa, pch = 19, ylab = "Stock level",
     xlab = "t")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-sbpfsts", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- if-option-properties-block-35 ----
res_current_block <- "if-option-properties-block-35"
b2 <- mapply(bin, 50, 52, 0.3, 2, 0.05, 2)
res_capture("if-option-properties-block-35-output-02", {
b2

})

## ---- fig-if-option-properties-tvobaotcobe ----
res_current_block <- "fig-if-option-properties-tvobaotcobe"
res_plot_begin("fig-if-option-properties-tvobaotcobe")
res_plot_observed <- withVisible({
S.seq <- seq(0, 80, 0.5)
# One-year maturity; the preceding two-step numerical example uses two years.
AEoptions <- mapply(bin, S.seq, 52, 0.3, 1, 0.05, 50)
plot(S.seq, unlist(AEoptions[4,]) - unlist(AEoptions[2,]),
     type = "l", lwd = 5, main = "The value of being American.",
     xlab = expression(paste(S[0])),
     ylab = "American minus European put")
abline(v = 52, lty = 2)
abline(h = 0, lty = 2)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-tvobaotcobe", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- if-option-properties-block-47 ----
res_current_block <- "if-option-properties-block-47"
u = 0.46
d = 0.34
set.seed(2, sample.kind = "Rounding")
a <- sample(c(1+u, 1-d), 5, replace = TRUE)
res_capture("if-option-properties-block-47-output-04", {
a

})

## ---- fig-if-option-properties-fysouadfaa ----
res_current_block <- "fig-if-option-properties-fysouadfaa"
res_plot_begin("fig-if-option-properties-fysouadfaa")
res_plot_observed <- withVisible({
barplot(c(0, a-1), ylim = c(-0.6, 0.6), ylab = expression(paste("Simple return: ", u, " or ", -d)),
        col = ifelse(c(0, a-1) < 0, "red", "blue"))
abline(h = 0)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-fysouadfaa", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- if-option-properties-block-49 ----
res_current_block <- "if-option-properties-block-49"
res_capture("if-option-properties-block-49-output-00", {
cumprod(a)

})

## ---- fig-if-option-properties-fysocrfaa ----
res_current_block <- "fig-if-option-properties-fysocrfaa"
res_plot_begin("fig-if-option-properties-fysocrfaa")
res_plot_observed <- withVisible({
plot(c(0:5), c(1, cumprod(a)), type = "b", lwd = 5,
     ylab = c("Wealth from $1"), xlab = c("Year"))

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-fysocrfaa", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- if-option-properties-block-51 ----
res_current_block <- "if-option-properties-block-51"
res_capture("if-option-properties-block-51-output-00", {
prod(a)

})

## ---- if-option-properties-block-52 ----
res_current_block <- "if-option-properties-block-52"
binomial_tree <- res_helper_52_0

## ---- if-option-properties-block-53 ----
res_current_block <- "if-option-properties-block-53"
set.seed(2, sample.kind = "Rounding")
res_capture("if-option-properties-block-53-output-01", {
binomial_tree(u = 0.46, d = 0.34, n = 5)

})
set.seed(2, sample.kind = "Rounding")
res_capture("if-option-properties-block-53-output-03", {
binomial_tree(u = 0.46, d = 0.34, n = 30)

})

## ---- fig-if-option-properties-tycraa ----
res_current_block <- "fig-if-option-properties-tycraa"
res_plot_begin("fig-if-option-properties-tycraa")
res_plot_observed <- withVisible({
u = 0.46
d = 0.34
n = 30
set.seed(2, sample.kind = "Rounding")
a.30 <- c(1, cumprod(sample(c(1+u, 1-d), n, replace = TRUE)))
a.30 <- as.data.frame(cbind(year = c(0:30), ret = a.30))
ggplot(a.30, aes(x = year, y = ret)) +
  geom_line(size = 1) +
  geom_point(aes(x = 5, y = 0.6128265), size = 6) +
      labs(y = "Wealth from $1", x = "Year",
       subtitle = "Evolution of $1 invested in year 0.") +
  scale_y_continuous(labels = scales::dollar)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-tycraa", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- if-option-properties-block-55 ----
res_current_block <- "if-option-properties-block-55"
u = 0.46
d = 0.34
n = 30
set.seed(2, sample.kind = "Rounding")
a.30x10k <- replicate(10000,
                  cumprod(sample(c(1+u, 1-d), n, replace = TRUE))) |>
  as.data.frame() |>
  mutate(year = c(1:30)) |>
  gather(V1:V10000, key = name, value = c.ret)
set.seed(2, sample.kind = "Rounding")
plot_paths <- a.30x10k |>
  distinct(name) |>
  slice_sample(n = 1000)

## ---- fig-if-option-properties-tycraamp ----
res_current_block <- "fig-if-option-properties-tycraamp"
res_plot_begin("fig-if-option-properties-tycraamp")
res_plot_observed <- withVisible({
a.30x10k |>
  semi_join(plot_paths, by = "name") |>
ggplot(aes(x = year, y = c.ret, color = name)) +
  geom_line(size = 1) +
  geom_point(aes(x = 0, y = 1), col = "black", size = 4) +
  theme(legend.position = "none", legend.title = element_blank()) +
  labs(y = "Wealth from $1", x = "Year",
  subtitle = "Sample of the evolution of $1 invested in year 0.") +
  scale_y_continuous(labels = scales::dollar)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-tycraamp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- if-option-properties-block-57 ----
res_current_block <- "if-option-properties-block-57"
losing_paths <- a.30x10k |>
  filter(year == 30, c.ret < 1) |>
  distinct(name)
res_capture("if-option-properties-block-57-output-02", {
nrow(losing_paths)

})

## ---- if-option-properties-block-58 ----
res_current_block <- "if-option-properties-block-58"
set.seed(2, sample.kind = "Rounding")
losing_paths_plot <- losing_paths |>
  slice_sample(n = min(1500, nrow(losing_paths)))

## ---- fig-if-option-properties-tycraa1sp ----
res_current_block <- "fig-if-option-properties-tycraa1sp"
res_plot_begin("fig-if-option-properties-tycraa1sp")
res_plot_observed <- withVisible({
a.30x10k |>
  semi_join(losing_paths_plot, by = "name") |>
  ggplot(aes(x = year, y = c.ret, color = name)) +
  geom_line(size = 1) +
  geom_point(aes(x = 0, y = 1), col = "black", size = 4) +
  theme(legend.position = "none", legend.title = element_blank()) +
  labs(y = "Wealth from $1", x = "Year",
  subtitle = "Sample of terminal-losing paths of $1 invested in year 0.") +
  scale_y_continuous(labels = scales::dollar)

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-tycraa1sp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-tylcraa1sp ----
res_current_block <- "fig-if-option-properties-tylcraa1sp"
res_plot_begin("fig-if-option-properties-tylcraa1sp")
res_plot_observed <- withVisible({
a.30x10k |>
  semi_join(losing_paths_plot, by = "name") |>
  ggplot(aes(x = year, y = log(c.ret), color = name)) +
  geom_line(linewidth = 0.7) +
  judgment_figure_theme() +
  geom_point(col = "black", alpha = 0.01, size = 1.2) +
  geom_point(aes(x = 0, y = log(1)), col = "black", size = 1.7) +
  theme(legend.position = "none",
        legend.title = element_blank()) +
  labs(y = "Log wealth (natural log)", x = "Year",
  subtitle = "Losing paths.")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-tylcraa1sp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-tylcraamp ----
res_current_block <- "fig-if-option-properties-tylcraamp"
res_plot_begin("fig-if-option-properties-tylcraamp")
res_plot_observed <- withVisible({
a.30x10k |>
  semi_join(plot_paths, by = "name") |>
ggplot(aes(x = year, y = log(c.ret), color = name)) +
  geom_line(linewidth = 0.7) +
  judgment_figure_theme() +
  geom_point(aes(x = 0, y = log(1)), size = 1.7, col = "black") +
  geom_point(col = "black", alpha = 0.01, size = 1.2) +
  theme(legend.position = "none", legend.title = element_blank()) +
  labs(y = "Log wealth (natural log)", x = "Year",
  subtitle = "Sample of the evolution of $1 invested in year 0.")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-tylcraamp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- if-option-properties-block-62 ----
res_current_block <- "if-option-properties-block-62"
set.seed(2, sample.kind = "Rounding")
res_capture("if-option-properties-block-62-output-01", {
summary(replicate(10000, binomial_tree(u = 0.46, d = 0.34, 30)))

})

## ---- if-option-properties-block-63 ----
res_current_block <- "if-option-properties-block-63"
res_capture("if-option-properties-block-63-output-00", {
median(replicate(10000, binomial_tree(u = 0.46, d = 0.34, 30)))

})

## ---- if-option-properties-block-64 ----
res_current_block <- "if-option-properties-block-64"
res_capture("if-option-properties-block-64-output-00", {
(1+0.06)^30

})

## ---- if-option-properties-block-65 ----
res_current_block <- "if-option-properties-block-65"
b <- sample(c(1+(-0.001), 1-(0.001)), 5, replace = TRUE)
res_capture("if-option-properties-block-65-output-01", {
b

})

## ---- if-option-properties-block-66 ----
res_current_block <- "if-option-properties-block-66"
res_capture("if-option-properties-block-66-output-00", {
cumprod(b)

})

## ---- if-option-properties-block-67 ----
res_current_block <- "if-option-properties-block-67"
res_capture("if-option-properties-block-67-output-00", {
prod(b)

})

## ---- if-option-properties-block-68 ----
res_current_block <- "if-option-properties-block-68"
binomial_tree <- res_helper_68_0
set.seed(2, sample.kind = "Rounding")
res_capture("if-option-properties-block-68-output-02", {
binomial_tree(u = (-0.001), d = (0.001), 5)

})
res_capture("if-option-properties-block-68-output-03", {
binomial_tree(u = (-0.001), d = (0.001), 30)

})

## ---- if-option-properties-block-69 ----
res_current_block <- "if-option-properties-block-69"
set.seed(2, sample.kind = "Rounding")
res_capture("if-option-properties-block-69-output-01", {
median(replicate(10000, binomial_tree(u = -0.001, d = 0.001, 30)))

})

## ---- if-option-properties-block-70 ----
res_current_block <- "if-option-properties-block-70"
set.seed(2, sample.kind = "Rounding")
res_capture("if-option-properties-block-70-output-01", {
median(replicate(1, binomial_tree(u = (0.46-0.001)/2,
                                      d = (0.34+0.001)/2, 30)))

})

## ---- if-option-properties-block-71 ----
res_current_block <- "if-option-properties-block-71"
u = 0.46
d = 0.34
xx = 8
set.seed(xx, sample.kind = "Rounding")
a30 <- sample(c(1+u, 1-d), 30, replace = TRUE)
u = - 0.001
d = 0.001
b30 <- sample(c(1+u, 1-d), 30, replace = TRUE)
u = (0.46 - 0.001)/2
d = (0.34 + 0.001)/2
set.seed(xx, sample.kind = "Rounding")
c30 <- sample(c(1+u, 1-d), 30, replace = TRUE)

## ---- if-option-properties-block-72 ----
res_current_block <- "if-option-properties-block-72"
abc <- as.data.frame(cbind(
  year = c(1:30), A = cumprod(a30),
  B = cumprod(b30), C = cumprod(c30)))
res_capture("if-option-properties-block-72-output-01", {
head(abc)

})

## ---- fig-if-option-properties-tycraabapcosp ----
res_current_block <- "fig-if-option-properties-tycraabapcosp"
res_plot_begin("fig-if-option-properties-tycraabapcosp")
res_plot_observed <- withVisible({
abc |>
  gather(A:C, key = name, value = c.ret) |>
  ggplot(aes(x = year, y = c.ret, color = name)) +
  geom_line(aes(linetype = name), linewidth = 0.9) +
  geom_point(aes(x = 0, y = 1), size = 1.9, col = "black") +
  labs(y = "Wealth from $1", x = "Year",
       colour = "Asset or portfolio", linetype = "Asset or portfolio") +
  scale_linetype_manual(values = c(A = "solid", B = "dotted", C = "longdash")) +
  scale_y_continuous(labels = scales::dollar) +
  judgment_figure_theme()

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-tycraabapcosp", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-tylcraabapcotfcr ----
res_current_block <- "fig-if-option-properties-tylcraabapcotfcr"
res_plot_begin("fig-if-option-properties-tylcraabapcotfcr")
res_plot_observed <- withVisible({
set.seed(2, sample.kind = "Rounding")
bx <- (replicate(10000, binomial_tree(u = -0.001, d = 0.001, 30)))
set.seed(2, sample.kind = "Rounding")
cx <- (replicate(10000, binomial_tree(u = (0.46-0.001)/2,
                                      d = (0.34+0.001)/2, 30)))
set.seed(2, sample.kind = "Rounding")
ax <-(replicate(10000, binomial_tree(u = 0.46, d = 0.34, 30)))
abcx <- as.data.frame(cbind(simulation = c(1:10000), A = ax, B = bx, C = cx))
abcx |>
  gather(A:C, key = name, value = c.ret) |>
  ggplot(aes(x = name, y = log(c.ret), color = name)) +
  geom_hline(yintercept = 0, lty = 2) +
  geom_boxplot() +
  theme(legend.position = "none") +
  labs(y = "Log terminal wealth at year 30", x = "")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-tylcraabapcotfcr", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-if-option-properties-tylcraabapcotfcradv ----
res_current_block <- "fig-if-option-properties-tylcraabapcotfcradv"
res_plot_begin("fig-if-option-properties-tylcraabapcotfcradv")
res_plot_observed <- withVisible({
parrondo_mass <- abcx |>
  gather(A:C, key = name, value = wealth) |>
  filter(name %in% c("A", "C")) |>
  mutate(log_wealth = round(log(wealth), 10)) |>
  count(name, log_wealth, name = "Count") |>
  group_by(name) |>
  mutate(Probability = Count / sum(Count)) |>
  ungroup()
parrondo_mass |>
  ggplot(aes(x = log_wealth, y = Probability, colour = name)) +
  geom_vline(xintercept = 0, lty = 2, alpha = 0.35) +
  geom_segment(aes(xend = log_wealth, yend = 0), linewidth = 0.6, alpha = 0.7) +
  geom_point(size = 1.6) +
  scale_colour_manual(values = c(A = "#C55616", C = "#165A96")) +
  theme(legend.position = "bottom") +
  labs(x = "Log terminal wealth at year 30", y = "Empirical probability mass", colour = "Portfolio")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-if-option-properties-tylcraabapcotfcradv", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value


## ---- if-option-properties-hull-replica ----
res_current_block <- "if-option-properties-hull-replica"
hull_replication <- hull_replica(20, 1.1, 0.9, 1, 0, 0.12, 3 / 12)
res_capture("if-option-properties-hull-replica-output-01", { hull_replication })

## ---- if-option-properties-hull-parity ----
res_current_block <- "if-option-properties-hull-parity"
hull_parity <- hull_parity_trade()
res_capture("if-option-properties-hull-parity-output-01", { hull_parity })

## ---- if-option-properties-spx-market ----
res_current_block <- "if-option-properties-spx-market"
spx_market <- spx_replay_summary(res_module_dir, "spx-demonstration", spx_review_summary)
res_capture("if-option-properties-spx-parity", { spx_market$parity })

## ---- fig-if-option-properties-spx-smile ----
res_current_block <- "fig-if-option-properties-spx-smile"
res_plot_begin("fig-if-option-properties-spx-smile")
spx_plot_smiles(spx_market$smile)
invisible(res_plot_end("fig-if-option-properties-spx-smile", NULL))

## ---- if-option-properties-hull-crr ----
res_current_block <- "if-option-properties-hull-crr"
hull_convergence <- hull_crr_checks()
res_capture("if-option-properties-hull-crr-output-01", { hull_convergence })

## ---- if-option-properties-hull-american ----
res_current_block <- "if-option-properties-hull-american"
hull_nodes <- hull_american_nodes()
res_capture("if-option-properties-hull-american-output-01", { hull_nodes })
