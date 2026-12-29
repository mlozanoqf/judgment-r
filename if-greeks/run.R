# Run from the extracted companion-r root in a fresh R session.
local({
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args)) Sys.setenv(RESULTS_OUTPUT_DIR = args[1])
  source("if-greeks/setup.R", local = TRUE)
  source(file.path(res_module_dir, "analysis.R"), local = TRUE)
  res_save(environment(), res_output_dir)
  cat("Results written to", normalizePath(res_output_dir), "\n")
})
