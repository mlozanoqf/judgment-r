# Rscript --vanilla ch04-asset-pricing/run.R [output-dir], from companion-r.
local({
  args <- commandArgs(trailingOnly = TRUE)
  source("ch04-asset-pricing/setup.R", local = TRUE)
  source("ch04-asset-pricing/analysis.R", local = TRUE)
  source("ch04-asset-pricing/output.R", local = TRUE)
  output_dir <- if (length(args)) args[1] else file.path(asset_chapter_dir, "output")
  save_asset_results(environment(), output_dir)
  cat("Chapter 4 results written to", normalizePath(output_dir), "\n")
})
