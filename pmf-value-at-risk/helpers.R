## ---- pmf-value-at-risk-block-34-helper ----
covEWMA <-
  function(factors, lambda = 0.96, return.cor = FALSE) {
    factor.names  = colnames(factors)
    t.factor      = nrow(factors)
    k.factor      = ncol(factors)
    factors       = as.matrix(factors)
    t.names       = rownames(factors)
    factor.means  = colMeans(factors)

    cov.f.ewma = array(,c(t.factor, k.factor, k.factor))
    cov.f = var(factors)  # unconditional variance as EWMA at time = 0
    FF = (factors[1, ] - factor.means) %*% t(factors[1,] - factor.means)
    cov.f.ewma[1,,] = (1 - lambda) * FF  + lambda * cov.f
    for (i in 2:t.factor) {
    FF = (factors[i, ] - factor.means) %*% t(factors[i, ] - factor.means)
    cov.f.ewma[i,,] = (1 - lambda) * FF  + lambda * cov.f.ewma[(i-1),,]
    }
    dimnames(cov.f.ewma) = list(t.names, factor.names, factor.names)

    if(return.cor) {
      cor.f.ewma = cov.f.ewma
      for (i in 1:dim(cor.f.ewma)[1]) {
        cor.f.ewma[i, , ] = cov2cor(cov.f.ewma[i, ,])
      }
      return(cor.f.ewma)
    } else {
      return(cov.f.ewma)
    }
  }

var_allocation_colours <- c(
  "Benchmark" = "#2166AC", "Minimum variance" = "#AA5A18",
  "Equal weights" = "#72478C", "CAC 40 target" = "#B32138"
)

var_index_names <- c("DJIA", "FTSE 100", "CAC 40", "Nikkei 225")
var_index_colours <- c("#2166AC", "#AA5A18", "#B32138", "#72478C")

var_loss_colours <- c("Gain" = "#2166AC", "Loss" = "#B32138")

var_loss_legend <- function(labels, colours, line_types, symbols) {
  graphics::legend("top", legend = labels, col = colours, lty = line_types,
                   pch = symbols, lwd = 1.5, bty = "n", ncol = 2,
                   inset = c(0, -0.22), xpd = NA, cex = 0.85)
}

var_weight_keys <- function(labels, weights) {
  weight_rows <- apply(weights, 2L, function(w) {
    paste(formatC(w, digits = 3, format = "f"), collapse = ", ")
  })
  paste0(labels, " (", weight_rows, ")")
}

var_opportunity_plot <- function(frontier_risk, frontier_mean, index_risk,
                                 index_mean, allocations, weight_keys,
                                 target_guide = NULL) {
  frontier <- data.frame(risk = frontier_risk, mean_return = frontier_mean)
  indices <- data.frame(
    risk = index_risk, mean_return = index_mean, label = var_index_names,
    label_x = index_risk + c(0.043, 0.055, 0.047, -0.09),
    label_y = index_mean + c(-0.0010, -0.0001, -0.0009, 0.0003)
  )
  allocations$label <- factor(allocations$label, levels = allocations$label)
  graph <- ggplot(frontier, aes(risk, mean_return)) +
    geom_hline(yintercept = 0, linewidth = 0.35, linetype = 3) +
    geom_abline(data = allocations,
                aes(slope = mean_return / risk, intercept = 0, colour = label),
                linetype = 3, linewidth = 0.45, show.legend = FALSE)
  if (!is.null(target_guide)) {
    graph <- graph +
      geom_abline(intercept = 0, slope = target_guide$index_slope,
                  linetype = 3, colour = "#566575", linewidth = 0.4) +
      geom_vline(xintercept = target_guide$risk, linetype = 3,
                 colour = "#566575", linewidth = 0.4)
  }
  graph +
    geom_path(linewidth = 0.8, colour = "#263746") +
    geom_point(data = indices, shape = 21, fill = "white", size = 2.1,
               stroke = 0.65) +
    geom_segment(data = indices, aes(xend = label_x, yend = label_y),
                 colour = "#506070", alpha = 0.4, linewidth = 0.35) +
    geom_text(data = indices, aes(x = label_x, y = label_y, label = label),
              size = 3, colour = "#263746") +
    geom_point(data = allocations, aes(colour = label), size = 3) +
    scale_colour_manual(values = var_allocation_colours, breaks = allocations$label,
                        labels = weight_keys) +
    scale_x_continuous(breaks = seq(0.8, 1.6, by = 0.2)) +
    scale_y_continuous(breaks = seq(-0.02, 0, by = 0.005)) +
    coord_cartesian(xlim = c(0.7, 1.6), ylim = c(-0.022, 0.01)) +
    labs(x = "Daily standard deviation (%)", y = "Mean daily return (%)",
         colour = NULL) +
    guides(colour = guide_legend(ncol = 1)) +
    judgment_figure_theme()
}
