# Rscript --vanilla chapters/validation-and-ensembles/run.R [output-dir], from the project folder.
local({
  args <- commandArgs(trailingOnly = TRUE)
  source("chapters/validation-and-ensembles/setup.R", local = TRUE)
  source("chapters/validation-and-ensembles/analysis.R", local = TRUE)
  source("chapters/validation-and-ensembles/output.R", local = TRUE)
  destination <- if (length(args)) args[1] else file.path(dirname(dirname(ml_chapter_dir)), "output", basename(ml_chapter_dir))
  save_ml_results(environment(), destination)
  cat("Results written to", normalizePath(destination), "\n")
})
