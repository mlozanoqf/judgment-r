bond_timeline <- function(bond, cash) {
  old_par <- par(mar = c(2.6, 0.6, 0.3, 0.6))
  on.exit(par(old_par))
  years <- c(0, bond$years)
  year_labels <- as.integer(format(bond$valuation_date, "%Y")) + years
  dates <- paste0(year_labels, format(bond$valuation_date, "-%m-%d"))
  receipt_colour <- "#245B81"
  cost_colour <- "#A03929"
  plot.new()
  plot.window(xlim = range(years) + c(-0.43, 0.76), ylim = c(-1.22, 1.55),
              xaxs = "i", yaxs = "i")
  segments(-0.28, 0, max(years) + 0.30, 0, col = "#7C8790")
  arrows(0, 0, 0, -0.54, col = cost_colour, length = 0.07, lwd = 1.7)
  arrows(bond$years, 0, bond$years, 0.54, col = receipt_colour,
         length = 0.07, lwd = 1.7)
  text(0, -0.79, sprintf("\u2212$%.2f", bond$price), col = cost_colour)
  text(bond$years, 0.80, sprintf("$%g", cash), col = receipt_colour)
  text(tail(bond$years, 1), 1.16,
       sprintf("$%g coupon + $%g principal", bond$coupon, bond$principal),
       cex = 0.84, col = "#263A4B")
  axis(1, at = years, labels = dates, tick = FALSE, cex.axis = 0.90,
       line = -0.75, col.axis = "#263A4B")
  mtext("Payment date", side = 1, line = 1.45, cex = 0.90)
}

bond_yield_curve <- function(bond, bond_price, yield) {
  old_par <- par(mar = c(4.0, 4.1, 0.7, 0.8))
  on.exit(par(old_par))
  grid <- seq(0, 0.12, length.out = 241)
  prices <- vapply(grid, bond_price, numeric(1))
  plot(100 * grid, prices, type = "n", ylim = range(prices),
       xlab = "Effective annual yield (%)", ylab = "Price (USD per 100 face)")
  abline(h = pretty(prices), col = "#E2E7ED")
  lines(100 * grid, prices, col = "#245B81", lwd = 2.4)
  segments(100 * yield, par("usr")[3], 100 * yield, bond$price, col = "#9BA5AE")
  segments(0, bond$price, 100 * yield, bond$price, col = "#9BA5AE")
  points(100 * yield, bond$price, pch = 19, cex = 1.12, col = "#A03929")
  text(100 * yield + 0.3, bond$price + 2,
       sprintf("USD %.2f at %.3f%%", bond$price, 100 * yield),
       pos = 4, cex = 0.90, col = "#A03929")
}

bond_spot_curve <- function(years, spot) {
  old_par <- par(mar = c(3.7, 4.3, 0.65, 0.8), mgp = c(2.4, 0.68, 0))
  on.exit(par(old_par))
  rates <- 100 * spot
  ticks <- seq(4, 5.5, by = 0.5)
  plot(years, rates, type = "n", axes = FALSE,
       xlim = range(years) + c(-0.22, 0.22), ylim = c(3.77, 5.90),
       xlab = "Maturity (years)", ylab = "")
  abline(h = ticks, col = "#E2E7ED")
  axis(1, at = years)
  axis(2, at = ticks, las = 1)
  mtext("Effective annual spot rate (%)", side = 2, line = 2.55, cex = 0.85)
  box(bty = "l", col = "#7C8790")
  points(years, rates, pch = 19, cex = 1.1, col = "#245B81")
  text(years, rates, paste0(rates, "%"), pos = 3, offset = 0.55,
       cex = 0.9, col = "#263A4B")
}

machine_frontier_plot <- function(cases, frontier, threshold, quoted_maintenance) {
  old_par <- par(mar = c(4.1, 5.3, 0.6, 0.6), mgp = c(2.6, 0.7, 0))
  on.exit(par(old_par))
  shares <- seq(min(cases$savings_share) - 0.03, max(cases$savings_share) + 0.025,
                length.out = 241)
  x <- 100 * shares
  lower <- min(cases$maintenance) - 500
  upper <- max(cases$maintenance) + 1800
  boundary <- frontier(shares)
  fill_boundary <- pmin(pmax(boundary, lower), upper)

  plot(x, boundary, type = "n", ylim = c(lower, upper), axes = FALSE,
       xaxs = "i", yaxs = "i",
       xlab = "Projected gross energy savings realized (%)",
       ylab = "")
  polygon(c(x, rev(x)), c(rep(lower, length(x)), rev(fill_boundary)),
          border = NA, col = "#E5EEF5")
  polygon(c(x, rev(x)), c(rep(upper, length(x)), rev(fill_boundary)),
          border = NA, col = "#F7ECE5")
  ticks <- seq(1000, floor(upper / 1000) * 1000, by = 1000)
  axis(1, at = pretty(x))
  axis(2, at = ticks, labels = format(ticks, big.mark = ","), las = 1)
  mtext("Additional annual maintenance (USD)", side = 2, line = 3.8)
  box(col = "#7C8790")
  lines(x, boundary, lwd = 2, col = "#263A4B")
  points(100 * cases$savings_share, cases$maintenance, pch = 19,
         col = "#263A4B")
  points(100 * threshold, quoted_maintenance, pch = 21, cex = 1.1,
         bg = "white", col = "#263A4B")
  text(100 * cases$savings_share, cases$maintenance, labels = cases$scenario,
       pos = 3, offset = 0.5, cex = 0.82, col = "#263A4B")
  text(mean(x), upper - 330, "Negative NPV", cex = 0.88, col = "#783B27")
  text(mean(x), lower + 190, "Positive NPV", cex = 0.88, col = "#245B81")
}

# A common axis keeps the retirement date fixed when deposits move.
saving_timeline <- function(dates, deferred, goal) {
  n <- max(dates)
  plans <- list(dates, dates - 1L, deferred)
  stopifnot(all(dates == seq_len(n)), all(deferred %in% dates))
  navy <- "#234B68"
  rust <- "#99471C"
  old <- par(mar = rep(0, 4), family = "sans", ps = 11, xaxs = "i", yaxs = "i")
  on.exit(par(old))
  plot.new()
  plot.window(c(0, 100), c(0, 100))
  x <- function(t) 26 + 70 * t / n
  y <- c(62, 38, 14)
  text(1, 93, "Deposit dates", adj = 0, font = 2)
  text(96, 93, paste0("Goal at year ", n, "     $", formatC(goal, format = "f",
       digits = 0, big.mark = ",")), adj = 1, col = rust, font = 2)
  text(1, 78, "Year", adj = 0)
  ticks <- unique(c(0:3, seq(5, n, by = 5), n - 1, n))
  text(x(ticks), 78, ticks, cex = .86)
  segments(x(0:n), 71, x(0:n), 7, col = "#E0E6EA")
  segments(x(n), 71, x(n), 7, col = rust, lwd = 1.6)
  for (j in seq_along(plans)) {
    text(1, y[j] + 4, c("Year-end", "Year-start", "Deferred")[j], font = 2, adj = 0)
    text(1, y[j] - 5, paste(length(plans[[j]]), "deposits"), cex = .85, adj = 0)
    segments(x(0), y[j], x(n), y[j], col = "#94A5B0")
    points(x(plans[[j]]), rep(y[j], length(plans[[j]])), pch = 21,
           bg = navy, col = "white", cex = 1.15)
  }
}

# The lower panel uses the same month centers as the installments above it.
car_loan_plot <- function(schedule) {
  s <- schedule
  t <- s$month
  stopifnot(all(t == seq_len(nrow(s))),
            max(abs(s$payment - s$principal - s$interest)) < 1e-7,
            max(abs(s$opening - s$principal - s$closing)) < 1e-7)
  navy <- "#234B68"
  rust <- "#B76028"
  old <- par(mar = rep(0, 4), family = "sans", ps = 11, xaxs = "i", yaxs = "i")
  on.exit(par(old))
  plot.new()
  plot.window(c(-.155 * max(t), max(t) + 1), c(0, 100))
  money <- function(x) formatC(x, format = "f", digits = 0, big.mark = ",")
  left <- -.145 * max(t)
  text(left, 95, "Monthly payment (USD)", font = 2, adj = 0)
  legend("topright", legend = c("Principal", "Interest"), fill = c(navy, rust),
         border = NA, bty = "n", horiz = TRUE, cex = .9, inset = c(0, .003))
  height <- function(amount) 58 + 28 * amount / max(s$payment)
  debt <- function(amount) 14 + 26 * amount / s$opening[1]
  panel <- function(map, limit) {
    ticks <- c(0, limit / 2, limit)
    segments(0, map(ticks), max(t) + .5, map(ticks), col = "#CED8DF")
    text(-.7, map(ticks), money(ticks), adj = 1, cex = .82)
  }
  panel(height, 1000 * ceiling(max(s$payment) / 1000))
  rect(t - .38, height(0), t + .38, height(s$principal), col = navy, border = NA)
  rect(t - .38, height(s$principal), t + .38, height(s$payment), col = rust, border = NA)
  text(left, 48, "Balance after payment (USD)", font = 2, adj = 0)
  panel(debt, s$opening[1])
  dates <- c(0, t)
  balance <- c(s$opening[1], s$closing)
  lines(dates, debt(balance), col = navy, lwd = 1.8)
  marks <- unique(c(seq(0, max(t), by = 6), max(t)))
  points(marks, debt(balance[marks + 1]), pch = 16, col = navy, cex = .7)
  text(marks, 8.5, marks, cex = .85)
  text(mean(range(dates)), 2.6, "Month", cex = .9)
}

# The continuation is a valuation at H, separate from the cash paid at H.
continuation_timeline <- function(cash, first, k, g) {
  H <- length(cash)
  stopifnot(k > g, g > -1)
  value <- first / (k - g)
  pv <- value / (1 + k)^H
  navy <- "#234B68"
  rust <- "#99471C"
  old <- par(mar = rep(0, 4), family = "sans", ps = 11, xaxs = "i", yaxs = "i")
  on.exit(par(old))
  plot.new()
  plot.window(c(0, 100), c(0, 100))
  x <- function(t) 10 + 83 * t / (H + 2)
  text(1, 93, "Distributions", adj = 0, font = 2)
  text(98, 93, sprintf("Growth after year %d     %g%% a year", H + 1, 100 * g),
       adj = 1, col = rust)
  ticks <- 0:(H + 2)
  segments(x(0), 60, x(H + 2), 60, col = "#617485", lwd = 1.2)
  arrows(x(H + 2), 60, 99, 60, col = rust, length = .06)
  segments(x(ticks), 58, x(ticks), 62, col = "#617485")
  text(x(ticks), 52, c("Today", paste("Year", ticks[-1])), cex = .88)
  labels <- c(paste0("$", cash), sprintf("$%g", first), sprintf("$%.2f", first * (1 + g)))
  cols <- c(rep(navy, H), rust, rust)
  arrows(x(ticks[-1]), 62, x(ticks[-1]), 72, col = cols, length = .06, lwd = 1.3)
  text(x(ticks[-1]), 79, labels, col = cols, font = 2)
  segments(x(H), 46, x(H), 32, lty = 3, col = rust)
  text(mean(x(H + 1:2)), 36, sprintf("Year %d onward", H + 1), col = rust, font = 2)
  arrows(x(H + 1), 28, x(H) + 2, 28, col = rust, lwd = 1.6, length = .075)
  text(mean(x(c(0, H))), 36, sprintf("Discount %d years at %g%%", H, 100 * k),
       col = navy, font = 2, cex = .9)
  arrows(x(H) - 2, 28, x(0) + 2, 28, col = navy, lwd = 1.6, length = .075)
  points(x(c(0, H)), c(28, 28), pch = 16, col = c(navy, rust), cex = .95)
  text(x(c(0, H)), 18, sprintf("$%.2f", c(pv, value)), font = 2, col = c(navy, rust))
  text(x(c(0, H)), 8, c("Present value", "Terminal value"), cex = .86)
}
