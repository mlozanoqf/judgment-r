# Optional presentation defaults for ordinary statistical graphics.
judgment_figure_theme <- function(base_size = 11, legend_position = "bottom") {
  ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::theme(
      text = ggplot2::element_text(colour = "#202B36"),
      axis.text = ggplot2::element_text(colour = "#344454", size = ggplot2::rel(0.9)),
      axis.title = ggplot2::element_text(face = "plain"),
      panel.grid.major = ggplot2::element_line(colour = "#E2E7ED", linewidth = 0.3),
      panel.grid.minor = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(face = "bold"),
      legend.position = legend_position,
      legend.text = ggplot2::element_text(size = ggplot2::rel(0.9)),
      legend.key.width = grid::unit(13, "pt"),
      plot.margin = ggplot2::margin(6, 8, 5, 6)
    )
}
