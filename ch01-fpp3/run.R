# Rscript --vanilla ch01-fpp3/run.R [output-dir], from companion-r.
local({
  args <- commandArgs(trailingOnly = TRUE)
  source("ch01-fpp3/setup.R", local = TRUE)
  source("ch01-fpp3/analysis.R", local = TRUE)
  source("ch01-fpp3/output.R", local = TRUE)
  destination <- if (length(args)) args[1] else file.path(fpp3_chapter_dir, "output")
  save_fpp3_results(environment(), destination)
  cat("Chapter 1 results written to", normalizePath(destination), "\n")
})
