# Results only: no book production dependencies.
save_ml_results <- function(envir, output_dir, figures = TRUE) {
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  objects <- get("objects", envir = envir)
  x <- mget(objects, envir = envir, inherits = FALSE)
  saveRDS(x, file.path(output_dir, "results.rds"), version = 3)
  for (name in objects) {
    if (is.data.frame(x[[name]]) && !any(vapply(x[[name]],is.list,logical(1)))) {
      out <- as.data.frame(x[[name]])
      for (column in names(out)) {
        if (inherits(out[[column]], c("Date", "yearmonth", "POSIXt")))
          out[[column]] <- as.character(out[[column]])
      }
      write.csv(out, file.path(output_dir, paste0(name, ".csv")), row.names = FALSE)
    }
  }
  if (figures) {
    dir.create(file.path(output_dir, "figures"), showWarnings = FALSE)
    plots <- get("ml_plots", envir = envir, inherits = FALSE)
    for (name in names(plots)) ggplot2::ggsave(file.path(output_dir, "figures", paste0(name, ".png")),
        plots[[name]], width = 6.5, height = 4.5, dpi = 180)
  }
  writeLines(capture.output(sessionInfo()), file.path(output_dir, "session-info.txt"))
  invisible(x)
}
