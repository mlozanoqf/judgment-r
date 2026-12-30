# Load from the root of the results companion: source("chapters/garch-volatility/setup.R").
garch_chapter_dir <- local({
  paths <- vapply(sys.frames(), function(frame) {
    if (is.null(frame$ofile)) "" else as.character(frame$ofile)[1]
  }, character(1))
  dirname(normalizePath(tail(paths[nzchar(paths)], 1), winslash = "/", mustWork = TRUE))
})
garch_data_dir <- Sys.getenv("GARCH_DATA_DIR", unset = file.path(garch_chapter_dir, "data"))
for (package in c("dplyr", "tidyr", "ggplot2", "tibble", "scales")) {
  if (!requireNamespace(package, quietly = TRUE)) {
    stop("Missing R package: ", package, ". See the companion README.")
  }
  suppressPackageStartupMessages(library(package, character.only = TRUE))
}
scales::number_options(big.mark = ",", decimal.mark = ".")
source(file.path(garch_chapter_dir, "helpers.R"), local = TRUE)
garch_plots <- list()
