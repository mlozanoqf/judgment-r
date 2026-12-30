# Start from the project folder: source("chapters/validation-and-ensembles/setup.R").
ml_chapter_dir <- local({
  paths <- vapply(sys.frames(), function(frame) {
    if (is.null(frame$ofile)) "" else as.character(frame$ofile)[1]
  }, character(1))
  dirname(normalizePath(tail(paths[nzchar(paths)], 1), winslash = "/", mustWork = TRUE))
})
ml_data_dir <- Sys.getenv("ML_DATA_DIR", unset = file.path(ml_chapter_dir, "data"))
# Reference calendar conventions; the model specifications and seeds are unchanged.
Sys.setenv(TZ = "UTC")
invisible(Sys.setlocale("LC_TIME", "C"))
invisible(Sys.setlocale("LC_COLLATE", "C"))
for (package in c("fpp3", "timetk", "tidyquant", "dplyr", "ggplot2", "tibble",
                  "sweep", "forecast", "seasonal", "lubridate", "rpart", "nnet")) {
  if (!requireNamespace(package, quietly = TRUE)) stop("Missing R package: ", package)
  suppressPackageStartupMessages(library(package, character.only = TRUE))
}
scales::number_options(big.mark = ",", decimal.mark = ".")
source(file.path(ml_chapter_dir, "..", "..", "support", "figure-theme.R"), local = TRUE)
ml_plots <- list()

source(file.path(ml_chapter_dir, "helpers.R"), local = TRUE)
source(file.path(ml_chapter_dir, "historical.R"), local = TRUE)
source(file.path(ml_chapter_dir, "..", "..", "support", "forecast-sales.R"), local = TRUE)
