local({
  script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1L])
  module <- dirname(normalizePath(script, mustWork = TRUE))
  source(file.path(module, "analysis.R"), local = TRUE)
  source(file.path(module, "figures.R"), local = TRUE)
  args <- commandArgs(trailingOnly = TRUE)
  destination <- if (length(args)) args[1L] else file.path(dirname(dirname(module)), "output", basename(module))
  dir.create(destination, recursive = TRUE, showWarnings = FALSE)

  results <- financial_management_results()
  tables <- names(results)[vapply(results, is.data.frame, logical(1))]
  for (name in tables) {
    utils::write.csv(results[[name]], file.path(destination, paste0(name, ".csv")), row.names = FALSE)
  }
  pdf_device <- if (capabilities("cairo")) grDevices::cairo_pdf else grDevices::pdf
  pdf_device(file.path(destination, "renegotiation_tree.pdf"), width = 6.2, height = 3.3)
  plot_renegotiation_tree(results)
  grDevices::dev.off()
  pdf_device(file.path(destination, "claim_payoffs.pdf"), width = 6.2, height = 3.8)
  plot_financial_claim_payoffs(results)
  grDevices::dev.off()
  pdf_device(file.path(destination, "order_blocks.pdf"), width = 6, height = 2.1)
  plot_fm_orders(results)
  grDevices::dev.off()
  pdf_device(file.path(destination, "underinvestment.pdf"), width = 6, height = 2.6)
  plot_fm_underinvestment(results)
  grDevices::dev.off()
  saveRDS(results, file.path(destination, "results.rds"))
  writeLines(capture.output(sessionInfo()), file.path(destination, "session-info.txt"))
  cat("Results written to", normalizePath(destination, mustWork = TRUE), "\n")
})
