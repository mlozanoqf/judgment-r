# Optional provider refresh, kept separate from the frozen reference inputs.
# From the companion root: Rscript --vanilla chapters/garch-volatility/download-data.R [new-directory]
local({
  args <- commandArgs(trailingOnly = TRUE)
  output_dir <- if (length(args)) args[[1]] else "chapters/garch-volatility/data/refreshed"
  files <- file.path(output_dir, c("training-prices.rds", "evaluation-prices.rds"))
  if (any(file.exists(files))) stop("Use a new directory; existing prices will not be overwritten.")
  if (!requireNamespace("tidyquant", quietly = TRUE)) stop("Install tidyquant; see the environment lock.")
  options(HTTPUserAgent = "Mozilla/5.0")
  if (!nzchar(Sys.getenv("CURL_CA_BUNDLE")) && nzchar(Sys.getenv("SSL_CERT_FILE"))) {
    Sys.setenv(CURL_CA_BUNDLE = Sys.getenv("SSL_CERT_FILE"))
  }
  training <- tidyquant::tq_get("^GSPC", from = "2015-07-10", to = "2020-07-10") |>
    dplyr::select(date, close) |>
    dplyr::rename(price = close)
  stopifnot(is.data.frame(training), nrow(training) > 2L, !anyNA(training))
  training_end <- max(training$date)
  evaluation <- tidyquant::tq_get("^GSPC", from = as.character(training_end + 1),
                                to = as.character(training_end + 60)) |>
    dplyr::select(date, close) |>
    dplyr::rename(price = close) |>
    dplyr::arrange(date) |>
    dplyr::filter(date > training_end) |>
    dplyr::slice_head(n = 20)
  stopifnot(nrow(evaluation) == 20L, !anyNA(evaluation),
            !anyDuplicated(evaluation$date), all(evaluation$price > 0))
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  saveRDS(training, files[[1]], version = 3)
  saveRDS(evaluation, files[[2]], version = 3)
  writeLines(c("Provider: Yahoo Finance; symbol: ^GSPC; field: close",
               "Training cutoff: 2020-07-10, exclusive; evaluation: next 20 closes",
               paste("Retrieved:", format(Sys.time(), tz = "UTC", usetz = TRUE))),
             file.path(output_dir, "download-info.txt"))
  cat("New Yahoo download saved in:", normalizePath(output_dir), "\n")
})
