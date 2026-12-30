# Rscript --vanilla chapters/time-series-forecasts/run.R [output-dir], from the project folder.
local({
  args <- commandArgs(trailingOnly = TRUE)
  source("chapters/time-series-forecasts/setup.R", local = TRUE)
  source("chapters/time-series-forecasts/analysis.R", local = TRUE)
  source("chapters/time-series-forecasts/output.R", local = TRUE)
  destination <- if (length(args)) args[1] else file.path(dirname(dirname(fpp3_chapter_dir)), "output", basename(fpp3_chapter_dir))
  save_fpp3_results(environment(), destination)
  cat("Results written to", normalizePath(destination), "\n")
})
