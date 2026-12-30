# Resolve this module from its own setup file, independent of the user's machine.
res_module_dir <- local({
  paths <- vapply(sys.frames(), function(frame)
    if (is.null(frame$ofile)) "" else as.character(frame$ofile)[1], character(1))
  dirname(normalizePath(tail(paths[nzchar(paths)], 1), mustWork = TRUE))
})
suppressPackageStartupMessages({
  library(dplyr)
  library(tibble)
  library(ggplot2)
  library(randomForest)
})
res_output_dir <- Sys.getenv("RESULTS_OUTPUT_DIR",
                            unset = file.path(dirname(dirname(res_module_dir)), "output", basename(res_module_dir)))
dir.create(res_output_dir, recursive = TRUE, showWarnings = FALSE)
source(file.path(res_module_dir, "helpers.R"), local = TRUE)
source(file.path(res_module_dir, "accounting.R"), local = TRUE)
source(file.path(res_module_dir, "presentation-helpers.R"), local = TRUE)
