# Start from the project folder: source("chapters/time-series-forecasts/setup.R").
fpp3_chapter_dir <- local({
  paths <- vapply(sys.frames(), function(frame) {
    if (is.null(frame$ofile)) "" else as.character(frame$ofile)[1]
  }, character(1))
  dirname(normalizePath(tail(paths[nzchar(paths)], 1), winslash = "/", mustWork = TRUE))
})
fpp3_data_dir <- Sys.getenv("FPP3_DATA_DIR", unset = file.path(fpp3_chapter_dir, "data"))
# Keep the calculation libraries and their order from the reference source.
for (package in c("fpp3", "timetk", "tidyquant", "dplyr", "ggplot2", "tibble",
                  "bit64", "sweep", "forecast", "seasonal", "tictoc")) {
  if (!requireNamespace(package, quietly = TRUE)) stop("Missing R package: ", package)
  suppressPackageStartupMessages(library(package, character.only = TRUE))
}
scales::number_options(big.mark = ",", decimal.mark = ".")
source(file.path(fpp3_chapter_dir, "..", "..", "support", "figure-theme.R"), local = TRUE)
fpp3_plots <- list()
source(file.path(fpp3_chapter_dir, "..", "..", "support", "forecast-sales.R"), local = TRUE)
