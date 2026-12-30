local({
  args <- commandArgs(trailingOnly = TRUE)
  source("chapters/business-valuation/setup.R", local = TRUE)
  source(file.path(bv_module_dir, "analysis.R"), local = TRUE)
  source(file.path(bv_module_dir, "figures.R"), local = TRUE)
  destination <- if (length(args)) args[[1]] else file.path(dirname(dirname(bv_module_dir)), "output", basename(bv_module_dir))
  dir.create(destination, recursive = TRUE, showWarnings = FALSE)
  destination <- normalizePath(destination, mustWork = TRUE)
  frozen <- normalizePath(file.path(bv_module_dir, "data"), mustWork = TRUE)
  is_frozen <- function(paths) paths == frozen | startsWith(paths, paste0(frozen, "/"))
  data <- Filter(is.data.frame, bv_outputs)
  planned <- file.path(destination, c(paste0(names(data), ".csv"),
    "forecast.pdf", "equity_bridge.pdf", "sensitivity.pdf", "values.pdf", "pilot.pdf", "results.rds", "session-info.txt"))
  existing <- planned[file.exists(planned)]
  target_paths <- if (length(existing)) normalizePath(existing, mustWork = TRUE) else character()
  if (is_frozen(destination) || any(is_frozen(target_paths))) {
    stop("Choose a results directory outside the frozen input data.")
  }
  for (name in names(data)) {
    write.csv(data[[name]], file.path(destination, paste0(name, ".csv")), row.names = FALSE)
  }
  pictures <- list(forecast = function() valuation_cash_flow_plot(bv_path),
    equity_bridge = function() valuation_equity_bridge(bv_bridge, bv$shares_m),
    sensitivity = function() valuation_sensitivity_plot(bv_sensitivity),
    values = function() valuation_lenses_plot(bv_value_lenses),
    pilot = function() valuation_pilot_plot(bv_option))
  for (name in names(pictures)) {
    grDevices::pdf(file.path(destination, paste0(name, ".pdf")), width = 6.4,
      height = if (name == "equity_bridge") 3.4 else 4.1)
    picture <- pictures[[name]]()
    if (inherits(picture, "ggplot")) print(picture)
    grDevices::dev.off()
  }
  saveRDS(bv_outputs, file.path(destination, "results.rds"))
  writeLines(capture.output(sessionInfo()), file.path(destination, "session-info.txt"))
  cat("Results written to", normalizePath(destination), "\n")
})
