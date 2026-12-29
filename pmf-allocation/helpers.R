# Calculation helpers use the shared support runtime.

quarterly_min_sd_weights <- function(R, portfolio, lookback = 60L) {
  quarter_ends <- xts::endpoints(R, on = "quarters")
  quarter_ends <- quarter_ends[quarter_ends >= lookback]
  weights <- vapply(quarter_ends, function(end) {
    rows <- seq.int(end - lookback + 1L, end)
    fit <- PortfolioAnalytics::optimize.portfolio(
      R[rows, ], portfolio = portfolio, optimize_method = "ROI"
    )
    PortfolioAnalytics::extractWeights(fit)[colnames(R)]
  }, numeric(ncol(R)))
  xts::xts(t(weights), order.by = zoo::index(R)[quarter_ends])
}

allocation_performance <- function(R) {
  summary <- PerformanceAnalytics::table.AnnualizedReturns(R)
  rownames(summary)[3L] <- "CAGR / annualized SD"
  summary
}

allocation_candidate_plot <- function(fit, allocations, label_x, label_y,
                                      guide_slope = NULL) {
  cloud <- PortfolioAnalytics::extractStats(fit)
  candidates <- data.frame(risk = cloud[, "StdDev"], return = cloud[, "mean"])
  assets <- data.frame(symbol = colnames(fit$R), risk = apply(fit$R, 2, sd),
                       return = colMeans(fit$R))
  assets$label_x <- assets$risk + unname(label_x[assets$symbol])
  assets$label_y <- assets$return + unname(label_y[assets$symbol])
  groups <- factor(allocations$label, levels = allocations$label)

  graph <- ggplot2::ggplot(candidates, ggplot2::aes(risk, return)) +
    ggplot2::geom_point(colour = "#536677", alpha = 0.22, size = 0.7)
  if (!is.null(guide_slope)) {
    graph <- graph + ggplot2::geom_abline(
      intercept = 0, slope = guide_slope, colour = "#B73342", linewidth = 0.6
    )
  }
  graph +
    ggplot2::geom_segment(
      data = assets, ggplot2::aes(xend = label_x, yend = label_y),
      colour = "#506070", alpha = 0.4, linewidth = 0.35
    ) +
    ggplot2::geom_point(data = assets, shape = 21, fill = "white",
                       colour = "#263746", size = 2.3, stroke = 0.65) +
    ggplot2::geom_text(data = assets,
                      ggplot2::aes(x = label_x, y = label_y, label = symbol),
                      size = 3, colour = "#263746") +
    ggplot2::geom_point(data = allocations, ggplot2::aes(colour = groups),
                       size = 3, show.legend = TRUE) +
    ggplot2::scale_colour_manual(values = allocations$colour) +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = 0.06)) +
    ggplot2::labs(x = "Monthly standard deviation (decimal)",
                  y = "Mean monthly return (decimal)", colour = NULL) +
    judgment_figure_theme()
}

portfolio_trade_volume <- function(R, weights, label, rebalance_on = NA) {
  path <- PerformanceAnalytics::Return.portfolio(
    R, weights = weights, rebalance_on = rebalance_on, verbose = TRUE
  )
  assets <- colnames(path$BOP.Weight) != "Residual"
  beginning <- path$BOP.Weight[, assets]
  ending <- path$EOP.Weight[, assets]
  trades <- beginning[-1, ] - zoo::coredata(ending[-nrow(ending), ])
  units <- rowSums(abs(trades)); units[units < 1e-12] <- 0
  data.frame(strategy = label, initial_units = sum(abs(beginning[1, ])),
             later_rebalances = sum(units > 0),
             annual_units = sum(units) / (nrow(beginning) / 12))
}
