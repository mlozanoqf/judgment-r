plot_financing_maturities <- function(maturities) {
  op <- par(mar = c(3, 3.9, 1, .6), mgp = c(2.55, .62, 0))
  on.exit(par(op))
  amount <- maturities$amount_musd / 1000
  x <- barplot(amount, axisnames = FALSE, ylab = "USD billions",
    ylim = c(0, 7.7), col = c("#a34f1d", rep("#235579", nrow(maturities) - 1L)),
    border = NA, las = 1)
  axis(1, at = x, labels = maturities$labels, tick = FALSE, cex.axis = .82, gap.axis = 0)
  text(x, amount + .17, formatC(amount, format = "f", digits = 2), pos = 3)
}

plot_financing_beta_reference <- function(interval, df) {
  op <- par(mar = c(3.65, 3.85, .7, .85), mgp = c(2.5, .7, 0))
  on.exit(par(op))
  estimate <- interval[["estimate"]]
  se <- interval[["se"]]
  ends <- interval[c("lower", "upper")]
  positions <- interval[c("lower", "estimate", "upper")]
  x <- seq(estimate - 4.4 * se, estimate + 4.4 * se, length.out = 401L)
  middle <- seq(ends[1L], ends[2L], length.out = 201L)
  reference_density <- function(beta) stats::dt((beta - estimate) / se, df) / se

  plot(x, reference_density(x), type = "n", ylim = c(0, 1.09 * reference_density(estimate)),
    xlab = "Microsoft equity beta", ylab = "Reference density", xaxt = "n",
    yaxs = "i", bty = "l", las = 1)
  polygon(c(middle[1L], middle, tail(middle, 1L)),
    c(0, reference_density(middle), 0), col = "#cde0eb", border = NA)
  segments(ends, 0, ends, reference_density(ends), lty = 2, lwd = 1.3, col = "#555b60")
  segments(estimate, 0, estimate, reference_density(estimate), lwd = 1.4, col = "#235579")
  lines(x, reference_density(x), col = "#235579", lwd = 2)
  axis(1, at = positions, labels = sprintf("%.3f", positions))
}

plot_financing_betas <- function(screen) {
  op <- par(mar = c(4, 3.8, 2.3, 1), mgp = c(2.55, .7, 0))
  on.exit(par(op))
  y <- rev(seq_len(nrow(screen)))
  x_range <- range(c(screen$low_60, screen$low_36, screen$high_60, screen$high_36))
  plot(NA, xlim = x_range + c(-.13, .13), ylim = c(.65, 3.35),
    xlab = "Equity beta", ylab = "", yaxt = "n", bty = "l")
  abline(v = c(0, 1), col = "#bbbfc2", lty = 2)
  axis(2, at = y, labels = screen$ticker, las = 1, tick = FALSE)
  segments(screen$low_60, y + .12, screen$high_60, y + .12, col = "#235579", lwd = 2)
  segments(screen$low_36, y - .12, screen$high_36, y - .12, col = "#a34f1d", lwd = 2)
  points(screen$beta_60, y + .12, pch = 16, col = "#235579")
  points(screen$beta_36, y - .12, pch = 17, col = "#a34f1d")
  legend("top", c("60 months", "36 months"), inset = c(0, -.20),
    xpd = TRUE, bty = "n", horiz = TRUE, pch = c(16, 17),
    col = c("#235579", "#a34f1d"))
}

plot_financing_investment <- function(funding) {
  path <- subset(funding$timeline, case == "stress" & debt > 0)
  plans <- split(path, path$debt)
  op <- par(no.readonly = TRUE)
  on.exit(par(op))
  par(mfrow = c(1, length(plans)), mar = c(2.2, 1.3, 2, .55),
    oma = c(.2, 2.9, 0, 0), mgp = c(1.7, .5, 0))
  cols <- c("#217269", "#235579", "#a34f1d")
  extrema <- range(c(path$end_cash, path$end_cash + path$principal,
    funding$summary$cash_at_issue, funding$cash_floor))
  limits <- extendrange(extrema, f = c(.11, .15))
  for (i in seq_along(plans)) {
    plan <- plans[[i]]
    opening <- funding$summary$cash_at_issue[match(plan$debt[1L], funding$summary$debt)]
    last <- nrow(plan)
    maturity <- plan$year[last]
    before <- plan$end_cash[last] + plan$principal[last]
    after <- plan$end_cash[last]
    plot(NA, xlim = c(-.18, 3.2), ylim = limits, xaxt = "n", yaxt = "n",
      xlab = "", ylab = "", bty = "l", main = paste("Debt", names(plans)[i]), cex.main = 1)
    axis(1, 0:3, c("Issue", "Y1", "Y2", "Due"), cex.axis = .86)
    if (i == 1L) {
      axis(2, las = 1, cex.axis = .9)
      text(0, funding$cash_floor + 4, "Cash floor", adj = c(0, 0), cex = .98,
        col = "#555b60")
    }
    abline(h = funding$cash_floor, col = "#555b60", lty = 2)
    balances <- c(opening, plan$end_cash[-last], before)
    dates <- c(0, plan$year)
    lines(dates, balances, col = cols[i], lwd = 1.5, lty = 3)
    segments(maturity, before, maturity, after, col = cols[i], lwd = 2)
    points(dates[-length(dates)], balances[-length(balances)], pch = 16, col = cols[i], cex = .78)
    points(maturity, before, pch = 21, bg = "white", col = cols[i], lwd = 1.4, cex = .9)
    points(maturity, after, pch = 16, col = cols[i], cex = .9)
    text(maturity, c(before, after), sprintf("%.3f", c(before, after)), pos = 2,
      offset = .40, cex = .98, col = cols[i])
  }
  mtext("Cash (USD millions)", side = 2, outer = TRUE, line = 1.1, cex = .85)
}

# Keep the stress cash and both promised payments fixed. The location
# of the dividing line shows which creditor bears the shortfall.
plot_financing_priority <- function(scenarios) {
  s <- scenarios[scenarios$case == "Stress", ]
  total <- s$cash_before_debt + s$project_cash
  gap <- s$original_debt_due + s$new_debt_due - total
  stopifnot(nrow(s) == 1L, gap > 0, total > max(s$new_debt_due, s$original_debt_due),
            abs(s$cash_for_original + s$new_debt_due - total) < 1e-8,
            abs(gap + s$net_due_date_cash) < 1e-8)
  old <- par(mar = rep(0, 4), family = "sans", ps = 11, xaxs = "i", yaxs = "i")
  on.exit(par(old))
  plot.new()
  plot.window(c(0, 100), c(0, 100))
  navy <- "#234B68"
  rust <- "#99471C"
  text(50, 94, sprintf("Year 3 cash under stress     %.3f + %.3f = %.3f",
       s$cash_before_debt, s$project_cash, total), font = 2)
  original <- c(s$cash_for_original, s$original_debt_due)
  newer <- total - original
  y <- c(69, 24)
  x <- 2 + 96 * original / total
  text(2, y + 13, c("New loan paid first", "Original loan paid first"), adj = 0, font = 2)
  rect(2, y - 7, x, y + 7, col = navy, border = NA)
  rect(x, y - 7, 98, y + 7, col = rust, border = NA)
  text((2 + x) / 2, y, sprintf("Original lender   %.3f", original), col = "white", font = 2)
  text((98 + x) / 2, y, sprintf("New  %.3f", newer), col = "white", font = 2, cex = .86)
  segments(x, y[1] - 7, x, y[2] + 7, lty = 2, col = "#485D70")
  arrows(x[1], 50, x[2], 50, code = 3, length = .06, col = rust, lwd = 1.5)
  text(x[1] - 2, 50, sprintf("%.3f shifts between lenders", gap), adj = 1, col = rust, font = 2)
  text(50, 7, sprintf("Promised payments     Original %.3f     New %.3f     (USD millions)",
       s$original_debt_due, s$new_debt_due), cex = .9)
}
