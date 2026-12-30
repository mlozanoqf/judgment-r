# From the project folder: source("chapters/linear-factor-models/setup.R").
asset_chapter_dir <- local({
  paths <- vapply(sys.frames(), function(frame) {
    if (is.null(frame$ofile)) "" else as.character(frame$ofile)[1]
  }, character(1))
  dirname(normalizePath(tail(paths[nzchar(paths)], 1), winslash = "/", mustWork = TRUE))
})
source(file.path(asset_chapter_dir, "..", "..", "support", "figure-theme.R"), local = TRUE)
asset_data_dir <- Sys.getenv("ASSET_DATA_DIR", unset = file.path(asset_chapter_dir, "data"))
for (package in c("tidyquant", "dplyr", "tidyr", "purrr", "readr", "lubridate",
                  "broom", "lmtest", "ggplot2", "tibble", "scales")) {
  if (!requireNamespace(package, quietly = TRUE)) stop("Missing R package: ", package)
  suppressPackageStartupMessages(library(package, character.only = TRUE))
}
scales::number_options(big.mark = ",", decimal.mark = ".")
asset_provider_inputs <- jsonlite::read_json(file.path(asset_data_dir, "provider-inputs.json"), simplifyVector = TRUE)
asset_ff_manifest <- readr::read_csv(file.path(asset_data_dir, asset_provider_inputs$ff_manifest),
  col_types = cols(.default = col_character()), show_col_types = FALSE)
asset_fund_manifest <- readr::read_csv(file.path(asset_data_dir, asset_provider_inputs$fund_manifest),
  col_types = cols(.default = col_character()), show_col_types = FALSE)
asset_reference_date <- as.Date(substr(asset_ff_manifest$downloaded_at_utc[1], 1, 10))
asset_fund_csv <- file.path(asset_data_dir, asset_provider_inputs$fund_prices)
stopifnot(identical(unname(tools::md5sum(asset_fund_csv)), asset_fund_manifest$csv_md5[[1]]))
asset_tables <- list()
asset_plots <- list()
source(file.path(asset_chapter_dir, "helpers.R"), local = TRUE)
source(file.path(asset_chapter_dir, "cochrane-bridges.R"), local = TRUE)
