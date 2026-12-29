## ---- fig-fm-renegotiation-tree ----
plot_renegotiation_tree <- function(results) {
  outcomes <- results$renegotiation_outcomes
  no_expansion <- outcomes[1L, ]
  invest_unaided <- outcomes[2L, ]
  cash_label <- function(x) paste0(if (x < 0) "-$" else "$", abs(x))
  net_pair <- function(row) {
    paste0("(", cash_label(row$shareholders), ", ", cash_label(row$creditor), ")")
  }
  accepted_payoff <- paste0("(c - ", cash_label(abs(invest_unaided$shareholders)),
                            ", ", cash_label(invest_unaided$creditor), " - c)")

  settings <- graphics::par(mar = c(0, 0, 0, 0), family = "sans")
  on.exit(graphics::par(settings))
  graphics::plot.new()
  graphics::plot.window(xlim = c(0, 7), ylim = c(0, 4), xaxs = "i", yaxs = "i")

  ink <- "#203746"
  muted <- "#53636B"
  edge <- function(x, y, xend, yend) {
    graphics::arrows(x, y, xend, yend, length = 0.065, angle = 24, col = ink, lwd = 1.1)
  }
  label <- function(x, y, value) graphics::text(x, y, value, cex = 0.84, col = ink)
  node <- function(x, y) graphics::points(x, y, pch = 22, bg = ink, col = ink, cex = 0.72)

  edge(1.12, 1.92, 2.89, 2.83)
  edge(1.12, 1.87, 2.89, 1.02)
  edge(2.96, 2.86, 5.0, 3.29)
  edge(2.96, 2.82, 5.0, 2.35)
  edge(2.96, 1.03, 5.0, 1.41)
  edge(2.96, 0.98, 5.0, 0.47)

  node(1.07, 1.90)
  node(2.92, 2.84)
  node(2.92, 1.00)
  graphics::text(1.07, 2.20, "Creditor", cex = 0.91, font = 2, col = ink)
  for (y in c(3.14, 1.76)) {
    graphics::text(2.92, y, "Shareholders", cex = 0.91, font = 2, col = ink)
  }

  label(1.87, 2.52, "No offer")
  label(1.80, 1.24, "Offer c")
  label(3.97, 3.36, "Do not invest")
  label(3.95, 2.33, "Invest unaided")
  label(4.13, 1.49, "Accept and invest")
  label(3.95, 0.53, "Reject")
  graphics::text(5.23, 3.82, "Net payoffs at T", cex = 0.91, font = 2, col = ink, adj = 0)
  graphics::text(5.23, 3.58, "(Shareholders, creditor)", cex = 0.81, col = muted, adj = 0)
  graphics::text(5.23, c(3.29, 2.35, 1.41, 0.47),
    c(net_pair(no_expansion), net_pair(invest_unaided), accepted_payoff, net_pair(no_expansion)),
    cex = 0.91, col = ink, adj = 0)
}

## ---- fig-fm-claim-payoffs ----
plot_financial_claim_payoffs <- function(results) {
  payments <- results$claim_payoff_grid
  debt <- results$inputs$debt_face
  stopifnot(is.data.frame(payments), nrow(payments) > 1L,
    all(c("assets", "shareholders", "creditor") %in% names(payments)),
    debt %in% payments$assets)
  settings <- graphics::par(mar = c(6.4, 4.7, 1.3, 0.8), family = "sans", las = 1)
  on.exit(graphics::par(settings))
  shareholder_ink <- "#165A96"
  creditor_ink <- "#C55C16"
  graphics::plot(payments$assets, payments$creditor, type = "l", lwd = 2.3,
    lty = 2, col = creditor_ink, xaxt = "n", xaxs = "r", yaxs = "r",
    xlim = range(payments$assets), ylim = c(0, 1.12 * max(payments$creditor,
      payments$shareholders)),
    xlab = "Assets available at maturity, V (US dollars)",
    ylab = "Payment at maturity (US dollars)")
  graphics::axis(1, at = payments$assets)
  graphics::abline(v = debt, lty = 3, col = "grey60")
  graphics::lines(payments$assets, payments$shareholders, lwd = 2.3,
    lty = 1, col = shareholder_ink)
  shown <- payments$assets %in% c(60, debt, 100, 140)
  graphics::points(payments$assets[shown], payments$creditor[shown],
    pch = 17, cex = 0.8, col = creditor_ink)
  graphics::points(payments$assets[shown], payments$shareholders[shown],
    pch = 16, cex = 0.8, col = shareholder_ink)
  graphics::text(debt, 1.08 * debt, paste0("Debt promise D = $", debt),
    pos = 4, cex = 0.82, col = "#203746")
  graphics::legend(x = graphics::grconvertX(0.5, "ndc", "user"),
    y = graphics::grconvertY(0.02, "ndc", "user"), xjust = 0.5, yjust = 0,
    legend = c("Creditor: min(V, D)", "Shareholders: max(V - D, 0)"),
    col = c(creditor_ink, shareholder_ink), lty = c(2, 1), pch = c(17, 16),
    lwd = 2.3, ncol = 2, bty = "n", xpd = NA, cex = 0.85)
  invisible(payments)
}

## ---- fig-fm-orders ----
plot_fm_orders <- function(results) {
  a <- results$operating_plans[1, ]
  n <- a$gross_units
  moved <- a$diverted_units
  stopifnot(n == moved + a$new_units, moved > 0, a$new_units > 0)
  navy <- "#234B68"
  rust <- "#99471C"
  old <- par(mar = rep(0, 4), family = "sans", ps = 11, xaxs = "i", yaxs = "i")
  on.exit(par(old))
  plot.new()
  plot.window(c(0, 100), c(0, 100))
  text(50, 91, sprintf("%d blocks expected at the second store", n), font = 2)
  # Each rectangle is one block. Moving a block between stores leaves
  # its contribution unchanged at a common margin.
  edges <- seq(5, 95, length.out = n + 1)
  transfer <- seq_len(n) <= moved
  rect(head(edges, -1) + .32, 64, tail(edges, -1) - .32, 79,
       col = ifelse(transfer, "white", navy),
       border = ifelse(transfer, rust, navy), lwd = 1.45)
  cut <- edges[moved + 1]
  x <- c(24, 74)
  for (j in 1:2) {
    bounds <- c(5, cut, 95)[j + 0:1] + c(.45, -.45)
    col <- c(rust, navy)[j]
    lines(c(bounds[1], bounds, bounds[2]), c(60, 56, 56, 60), col = col)
    lines(c(mean(bounds), x[j], x[j]), c(56, 48, 43), col = col)
  }
  text(x, 35, c(sprintf("%d transferred", moved), sprintf("%d new to Alder", a$new_units)),
       col = c(rust, navy), font = 2)
  displaced <- moved * a$unit_margin
  text(x, 21, c(sprintf("$%g gained, $%g displaced", displaced, displaced),
                sprintf("%d blocks at $%g each", a$new_units, a$unit_margin)), cex = .92)
  text(x, 8, c("$0 additional contribution",
              sprintf("$%g additional contribution", a$new_units * a$unit_margin)),
       col = c(rust, navy), font = 2, cex = .92)
}

## ---- fig-fm-underinvestment ----
plot_fm_underinvestment <- function(results) {
  terms <- results$inputs
  outcomes <- results$renegotiation_outcomes[1:2, ]
  lender <- diff(outcomes$creditor)
  owners <- terms$completion_receipt - lender
  cost <- terms$completion_cost
  net <- owners - cost
  stopifnot(net == diff(outcomes$shareholders), net + lender == terms$completion_receipt - cost)
  navy <- "#234B68"
  rust <- "#99471C"
  old <- par(mar = rep(0, 4), family = "sans", ps = 11, xaxs = "i", yaxs = "i")
  on.exit(par(old))
  plot.new()
  plot.window(c(0, 100), c(0, 100))
  text(50, 94, sprintf("Completing the job adds $%g in receipts", terms$completion_receipt), font = 2)
  x <- c(25, 75)
  cols <- c(navy, rust)
  lines(c(50, 50), c(87, 82), col = "grey40")
  segments(25, 82, 75, 82, col = "grey40")
  arrows(x, 82, x, 74, length = .065, col = cols, lwd = 1.4)
  text(x, 67, c("Existing creditor", "Shareholders"), col = cols, font = 2)
  text(x, 54, sprintf("Extra receipts    $%g", c(lender, owners)))
  text(x, 42, sprintf("Cash contributed    $%g", c(0, cost)))
  segments(x - 17, 34, x + 17, 34, col = cols, lwd = 1.3)
  text(x, 26, c(sprintf("Gain of $%g", lender), sprintf("Loss of $%g", -net)),
       col = cols, font = 2)
  text(50, 8, sprintf("Combined gain      $%g  -  $%g  =  $%g", lender, -net, terms$completion_receipt - cost),
       font = 2)
}
