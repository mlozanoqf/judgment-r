# Rscript --vanilla ch02-machine-learning/run.R [output-dir], from companion-r.
local({
  args <- commandArgs(trailingOnly = TRUE)
  source("ch02-machine-learning/setup.R", local = TRUE)
  source("ch02-machine-learning/analysis.R", local = TRUE)
  source("ch02-machine-learning/output.R", local = TRUE)
  destination <- if (length(args)) args[1] else file.path(ml_chapter_dir, "output")
  save_ml_results(environment(), destination)
  cat("Chapter 2 results written to", normalizePath(destination), "\n")
})
