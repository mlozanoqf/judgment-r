# Run from the companion root in a fresh R process:
# Rscript --vanilla chapters/garch-volatility/run.R [output-directory]
local({
  args <- commandArgs(trailingOnly = TRUE)
  if (!file.exists("chapters/garch-volatility/setup.R")) {
    stop("Set your working directory to the companion root; see README.md.")
  }
  source("chapters/garch-volatility/setup.R", local = globalenv())
  sys.source(file.path(garch_chapter_dir, "analysis.R"), envir = globalenv())
  source(file.path(garch_chapter_dir, "output.R"), local = TRUE)
  output_dir <- if (length(args)) args[[1]] else file.path(dirname(dirname(garch_chapter_dir)), "output", basename(garch_chapter_dir))
  save_garch_results(globalenv(), output_dir)
  cat("Results:", normalizePath(output_dir, winslash = "/"), "\n")
})
