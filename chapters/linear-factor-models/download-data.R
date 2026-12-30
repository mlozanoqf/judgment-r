# Optional fresh responses; reference inputs are never overwritten.
# From the project folder: Rscript --vanilla chapters/linear-factor-models/download-data.R [new-empty-dir]
local({
  args <- commandArgs(trailingOnly = TRUE)
  source("chapters/linear-factor-models/setup.R", local = TRUE)
  options(HTTPUserAgent = "Mozilla/5.0", download.file.method = "libcurl", timeout = 180)
  download_date <- Sys.Date()
  data_archive_root <- if (length(args)) args[[1]] else file.path(asset_chapter_dir, "refreshed", format(Sys.time(), "%Y%m%dT%H%M%S", tz="UTC"))
  if (dir.exists(data_archive_root) && length(list.files(data_archive_root, all.files=TRUE, no..=TRUE)))
    stop("Choose a new empty directory; existing files will not be replaced.")
  dir.create(data_archive_root, recursive = TRUE, showWarnings = FALSE)
download_ff_csv <- function(url, skip, source_id) {
  zip_file <- tempfile(fileext = ".zip")
  unzip_dir <- tempfile()
  dir.create(unzip_dir)

  download_ok <- tryCatch(
    {
      utils::download.file(url, zip_file, mode = "wb", quiet = TRUE, method = "libcurl")
      TRUE
    },
    error = function(error) FALSE,
    warning = function(warning) FALSE
  )

  if (!download_ok && nzchar(Sys.which("curl.exe"))) {
    status <- system2(
      Sys.which("curl.exe"),
      c("-L", "-s", "-o", zip_file, url),
      stdout = TRUE,
      stderr = TRUE
    )
    download_ok <- file.exists(zip_file) && file.info(zip_file)$size > 0
  }

  if (!download_ok) {
    stop("Could not download Fama-French data from: ", url, call. = FALSE)
  }

  utils::unzip(zip_file, exdir = unzip_dir)

  csv_file <- list.files(unzip_dir, pattern = "\\.csv$|\\.CSV$", full.names = TRUE)

  if (!length(csv_file)) {
    stop("No CSV file found in downloaded archive: ", url, call. = FALSE)
  }

  csv_file <- csv_file[[1]]
  header_lines <- readLines(csv_file, n = 20, warn = FALSE)
  version_lines <- grep("CRSP database", header_lines, value = TRUE, fixed = TRUE)
  declared_version <- if (length(version_lines)) version_lines[[1]] else NA_character_
  version_match <- regexpr("[0-9]{6}", declared_version)
  crsp_version <- if (!is.na(declared_version) && version_match[[1]] > 0) {
    regmatches(declared_version, version_match)
  } else {
    "unknown"
  }

  snapshot_dir <- file.path(
    data_archive_root,
    paste0("crsp-", crsp_version),
    paste0("downloaded-", format(download_date, "%Y-%m-%d"))
  )
  dir.create(snapshot_dir, recursive = TRUE, showWarnings = FALSE)

  snapshot_zip <- file.path(snapshot_dir, paste0(source_id, ".zip"))
  snapshot_csv <- file.path(snapshot_dir, paste0(source_id, ".csv"))

  copied <- c(
    file.copy(zip_file, snapshot_zip, overwrite = TRUE),
    file.copy(csv_file, snapshot_csv, overwrite = TRUE)
  )

  if (!all(copied)) {
    stop("Could not archive the downloaded source files for: ", source_id, call. = FALSE)
  }

  list(
    data = readr::read_csv(
      csv_file,
      skip = skip,
      show_col_types = FALSE,
      progress = FALSE
    ),
    metadata = tibble(
      source = source_id,
      url = url,
      downloaded_at_utc = format(Sys.time(), tz = "UTC", usetz = TRUE),
      crsp_version = crsp_version,
      declared_version = declared_version,
      archive_zip = gsub("\\\\", "/", snapshot_zip),
      archive_csv = gsub("\\\\", "/", snapshot_csv),
      zip_md5 = unname(tools::md5sum(snapshot_zip)),
      csv_md5 = unname(tools::md5sum(snapshot_csv)),
      snapshot_dir = snapshot_dir
    )
  )
}

  urls <- setNames(asset_ff_manifest$url, asset_ff_manifest$source)
  skips <- c(ff3 = 3, momentum = 13, ff5 = 3, portfolios_25 = 15)
  downloads <- lapply(names(urls), function(id) download_ff_csv(urls[[id]], skips[[id]], id))
  manifest <- bind_rows(lapply(downloads, `[[`, "metadata"))
  write_csv(manifest, file.path(data_archive_root, "ff-manifest.csv"))
  fund <- tq_get("FCNTX", from = "1980-01-01", to = as.Date("2020-12-31"), get = "stock.prices")
  stopifnot(nrow(fund) > 0, all(c("date", "adjusted") %in% names(fund)))
  fund_path <- file.path(data_archive_root, "FCNTX_daily_prices.csv")
  write_csv(fund, fund_path)
  fund_manifest <- tibble(source="FCNTX",provider="Yahoo Finance via tidyquant::tq_get",
    requested_from=as.Date("1980-01-01"),requested_to=as.Date("2020-12-31"),
    downloaded_at_utc=format(Sys.time(),tz="UTC",usetz=TRUE),
    first_observation=min(fund$date),last_observation=max(fund$date),observations=nrow(fund),
    archive_csv=fund_path,csv_md5=unname(tools::md5sum(fund_path)))
  write_csv(fund_manifest, file.path(data_archive_root, "fund-manifest.csv"))
  writeLines(capture.output(sessionInfo()), file.path(data_archive_root,"session-info.txt"))
  cat("New responses saved separately in", normalizePath(data_archive_root), "\n")
  cat("Provider revisions require an explicit new analysis; they do not replace the reference run.\n")
})
