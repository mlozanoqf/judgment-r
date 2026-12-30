# Rscript --vanilla chapters/linear-factor-models/run.R [output-dir], from the project folder.
local({
  args <- commandArgs(trailingOnly = TRUE)
  source("chapters/linear-factor-models/setup.R", local = TRUE)
  source("chapters/linear-factor-models/analysis.R", local = TRUE)
  source("chapters/linear-factor-models/output.R", local = TRUE)
  output_dir <- if (length(args)) args[1] else file.path(dirname(dirname(asset_chapter_dir)), "output", basename(asset_chapter_dir))
  save_asset_results(environment(), output_dir)
  cat("Results written to", normalizePath(output_dir), "\n")
})
