valuation_cash_flow_plot <- function(path) {
  values <- data.frame(
    year = rep(path$year, 2L),
    value = c(path$nopat, path$fcff) / 1000,
    series = factor(rep(c("NOPAT", "Full-year FCFF"), each = nrow(path)),
      levels = c("NOPAT", "Full-year FCFF", "2026 cash after valuation date")))
  stub <- data.frame(year = path$year[1L], value = path$dated_fcff[1L] / 1000,
    series = factor("2026 cash after valuation date", levels = levels(values$series)))
  ggplot2::ggplot(values, ggplot2::aes(year, value, color = series, shape = series)) +
    ggplot2::geom_line(linewidth = 0.75) +
    ggplot2::geom_point(size = 1.9) +
    ggplot2::geom_point(data = stub, size = 2.5, stroke = 0.8) +
    ggplot2::scale_color_manual(values = c("#234466", "#B76028", "#B76028"), drop = FALSE) +
    ggplot2::scale_shape_manual(values = c(16, 17, 1), drop = FALSE) +
    ggplot2::scale_x_continuous(breaks = seq(2026, 2034, by = 2)) +
    ggplot2::scale_y_continuous(limits = c(0, 1.1 * max(c(path$nopat, path$fcff)) / 1000),
      expand = ggplot2::expansion(mult = c(0, 0.02))) +
    ggplot2::labs(x = "Fiscal year", y = "USD billions", color = NULL, shape = NULL) +
    judgment_figure_theme(base_size = 11) +
    ggplot2::theme(legend.text = ggplot2::element_text(size = 9)) +
    ggplot2::guides(color = ggplot2::guide_legend(nrow = 2, byrow = TRUE),
      shape = ggplot2::guide_legend(nrow = 2, byrow = TRUE))
}

valuation_sensitivity_plot <- function(grid) {
  w <- sort(unique(grid$WACC))
  g <- sort(unique(grid$Growth))
  values <- matrix(grid$Price, nrow = length(w), ncol = length(g))
  plot(NA, xlim = c(.5, length(g) + .5), ylim = c(.5, length(w) + .5),
    xaxt = "n", yaxt = "n", xlab = "Terminal growth (% per year)", ylab = "Annual WACC (%)")
  palette <- grDevices::colorRampPalette(c("#F7ECE0", "#9CC1D9"))(12)
  cell <- cut(values, breaks = 12, labels = FALSE)
  rect(match(grid$Growth, g) - .5, match(grid$WACC, w) - .5,
    match(grid$Growth, g) + .5, match(grid$WACC, w) + .5,
    col = palette[cell], border = "white")
  text(match(grid$Growth, g), match(grid$WACC, w), sprintf("%.2f", grid$Price), cex = 0.85)
  axis(1, seq_along(g), sprintf("%.1f", 100 * g))
  axis(2, seq_along(w), sprintf("%.2f", 100 * w), las = 1)
  rect(2.5, 2.5, 3.5, 3.5, border = "#234466", lwd = 2)
}

valuation_lenses_plot <- function(lenses) {
  # If a positive premium cannot be quoted in cents, there is no offer to plot.
  lenses <- lenses[!(lenses$Approach == "Conditional buyer offer" & is.na(lenses$Per_share)), ]
  y <- rev(seq_len(nrow(lenses)))
  saved <- par(mar = c(4.2, 9.8, 1, 1))
  on.exit(par(saved), add = TRUE)
  point_col <- rep("#234466", nrow(lenses))
  point_col[lenses$Approach %in% c("Conditional buyer offer", "Buyer ceiling")] <- "#B76028"
  point_col[lenses$Approach == "Market close"] <- "#525252"
  plot(lenses$Per_share, y, xlim = extendrange(c(0, lenses$Per_share), f = c(0, .08)),
    ylim = c(.5, max(y) + .5), xlab = "USD per share", ylab = "", yaxt = "n", las = 1,
    pch = 16, col = point_col, cex = 1.2)
  axis(2, at = y, labels = lenses$Approach, las = 1, tick = FALSE, cex.axis = .75)
  abline(v = tail(lenses$Per_share, 1), col = adjustcolor("#525252", alpha.f = .45))
  points(lenses$Per_share, y, pch = 16, col = point_col, cex = 1.2)
  label <- ifelse(lenses$Approach == "Buyer ceiling", sprintf("%.6f", lenses$Per_share),
                  sprintf("%.2f", lenses$Per_share))
  text(lenses$Per_share, y, label, pos = 2, offset = .65, cex = .79, col = point_col)
}

valuation_pilot_plot <- function(pilot) {
  states <- pilot$states
  routes <- pilot$strategies
  stopifnot(nrow(states) == 2L, nrow(routes) == 3L)
  ink <- "#213D58"
  pilot_ink <- "#8B4119"
  quiet <- "#59616A"
  line_col <- "#84909A"
  saved <- par(mar = rep(0.2, 4), xaxs = "i", yaxs = "i")
  on.exit(par(saved), add = TRUE)
  plot.new()
  plot.window(xlim = c(0, 100), ylim = c(0, 100))
  num <- function(x, digits) formatC(x, digits = digits, format = "f", big.mark = ",")
  signed <- function(x) paste0(ifelse(x > 0, "+", ""), num(x, 0))
  label <- function(x, y, words, col = ink, cex = .83, font = 1, align = 0) {
    text(x, y, words, adj = c(align, .5), col = col, cex = cex, font = font)
  }
  connect <- function(x0, y0, x1, y1) {
    arrows(x0, y0, x1, y1, length = .045, angle = 24, col = line_col, lwd = .85)
  }

  label(2, 96, "Decision today (t = 0)", font = 2)
  label(47, 96, "Demand and rollout (t = 1)", font = 2)
  label(99, 90, "Net at t = 1", cex = .75, font = 2, align = 1)
  segments(2, 90, 39, 90, col = "#ABB3BA")
  segments(47, 90, 82, 90, col = "#ABB3BA")
  rect(1, 47, 99.5, 78, col = "#EFF4F8", border = NA)
  rect(1, 5, 99.5, 45, col = "#F9F1E8", border = NA)

  route_y <- c(83, 62, 25)
  segments(7, min(route_y), 7, max(route_y), col = line_col)
  segments(4, route_y[2], 7, route_y[2], col = line_col)
  points(3.4, route_y[2], pch = 22, bg = ink, col = ink, cex = .86)
  for (i in seq_along(route_y)) {
    connect(7, route_y[i], 11, route_y[i])
    hue <- if (i == 3L) pilot_ink else ink
    route_name <- c("Decline now", "Commit without pilot", "Run pilot")[i]
    label(12.5, route_y[i] + 2.2, route_name, col = hue, font = 2)
    label(12.5, route_y[i] - 2.7,
      paste0("Cost ", num(routes$cost_at_decision[i], 0),
        "   |   NPV ", num(routes$net_pv[i], 2)),
      col = quiet, cex = .77)
  }
  label(47, route_y[1], "No rollout", col = quiet)
  label(99, route_y[1], "0", col = quiet, align = 1)

  # Each route meets the same demand distribution. Only the pilot leaves
  # a decision after observing the state.
  state_y <- list(c(71, 54), c(36, 14))
  for (i in seq_along(state_y)) {
    y <- state_y[[i]]
    start_y <- route_y[i + 1L]
    hue <- if (i == 1L) ink else pilot_ink
    segments(36, start_y, 42, start_y, col = line_col)
    segments(42, min(y), 42, max(y), col = line_col)
    points(42, start_y, pch = 21, bg = "white", col = hue, cex = .77)
    for (j in seq_len(nrow(states))) {
      connect(42, y[j], 46, y[j])
      label(47, y[j] + 2.3,
        paste0(states$state[j], " (", num(100 * states$probability[j], 0), "%)"),
        col = hue, font = 2)
      label(47, y[j] - 2.6, paste0("Operating value ", num(states$rollout_value[j], 0)),
        col = quiet, cex = .78)
      invest <- paste("Invest", num(pilot$rollout_cost, 0))
      if (i == 1L) {
        connect(66, y[j], 71, y[j])
        label(73, y[j], invest)
        label(99, y[j], signed(states$forced_net[j]), align = 1)
      } else {
        # State is known before this decision. The unused action is shown too.
        connect(66, y[j], 69.5, y[j])
        points(70.7, y[j], pch = 22, bg = "white", col = hue, cex = .73)
        pay_y <- y[j] + c(3.2, -3.2)
        segments(71.8, y[j], 75, pay_y, col = line_col)
        chosen <- c(states$decision[j] == "Roll out", states$decision[j] == "Abandon")
        for (a in 1:2) {
          ccol <- if (chosen[a]) hue else quiet
          font <- if (chosen[a]) 2 else 1
          label(76, pay_y[a], c(invest, "Abandon")[a], col = ccol, font = font)
          label(99, pay_y[a], c(signed(states$forced_net[j]), "0")[a],
            col = ccol, font = font, align = 1)
        }
      }
    }
  }
}

# All bars use the same dollar scale. The last division changes the unit.
valuation_equity_bridge <- function(bridge, shares_m) {
  v <- bridge$Amount
  stopifnot(length(v) == 6L, shares_m > 0, v[5] <= 0,
            abs(sum(v[1:2]) - v[3]) < 1e-7, abs(sum(v[3:5]) - v[6]) < 1e-7)
  navy <- "#234B68"
  teal <- "#227568"
  rust <- "#99471C"
  old <- par(mar = rep(0, 4), family = "sans", ps = 11, xaxs = "i", yaxs = "i")
  on.exit(par(old))
  plot.new()
  plot.window(c(.36, 6.64), c(-.47, 1.29))
  start <- c(0, v[1], 0, v[3], v[3] + v[4], 0)
  end <- start + v
  scale <- max(start, end)
  i <- seq_along(v)
  colors <- c(teal, teal, navy, teal, rust, navy)
  text(.42, 1.225, "USD millions", adj = 0, cex = .9)
  segments(.55, 0, 6.45, 0, col = "#8393A0")
  segments(i[-6] + .32, end[-6] / scale, i[-6] + .68, end[-6] / scale,
           col = "#637783", lty = 2)
  rect(i - .32, start / scale, i + .32, end / scale, col = colors, border = colors)
  label <- formatC(abs(v), format = "f", digits = 3, big.mark = ",")
  label[4:5] <- paste0(c("+", "-"), label[4:5])
  text(i, pmax(start, end) / scale + .065, label, col = colors, font = 2, cex = .78)
  text(i, -.13, c("Forecast\nPV", "Terminal\nPV", "Operating\nvalue",
                  "Cash", "Funded\ndebt", "Common\nequity"), cex = .89)
  segments(.5, -.25, 6.5, -.25, col = "#ADBDC6")
  numerator <- sprintf("%s million dollars  /  %.6f million shares", label[6], shares_m)
  per_share <- sprintf("$%.2f per share", v[6] / shares_m)
  text(3.5, -.36, bquote(bold(.(numerator)) %~~% bold(.(per_share))),
       col = navy, cex = .94)
}
