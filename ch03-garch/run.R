# Run from the companion root in a fresh R process:
# Rscript --vanilla ch03-garch/run.R [output-directory]
local({
  args <- commandArgs(trailingOnly = TRUE)
  if (!file.exists("ch03-garch/setup.R")) {
    stop("Set your working directory to the companion root; see README.md.")
  }
  source("ch03-garch/setup.R", local = globalenv())
  sys.source(file.path(garch_chapter_dir, "analysis.R"), envir = globalenv())
  source(file.path(garch_chapter_dir, "output.R"), local = TRUE)
  output_dir <- if (length(args)) args[[1]] else file.path(garch_chapter_dir, "output")
  save_garch_results(globalenv(), output_dir)
  cat("Chapter 3 results:", normalizePath(output_dir, winslash = "/"), "\n")
})
