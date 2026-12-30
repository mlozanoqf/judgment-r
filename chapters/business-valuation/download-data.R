# Optional SEC re-extraction. The committed input tables are never replaced.
# Rscript --vanilla chapters/business-valuation/download-data.R [new-output-directory]
download_orly <- function(directory) {
  agent <- Sys.getenv("SEC_USER_AGENT")
  if (!grepl("[^[:space:]@]+@[^[:space:]@]+[.][^[:space:]@]+", agent) ||
      grepl("[\r\n]", agent) || !grepl("[[:space:]]", agent)) {
    stop("Set SEC_USER_AGENT to your organization name followed by a working contact email.")
  }
  script_path <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[[1]])
  chapter <- dirname(normalizePath(script_path, mustWork = TRUE))
  input <- normalizePath(file.path(chapter, "data"), mustWork = TRUE)
  if (length(directory) == 0L) {
    directory <- file.path(chapter, "refreshed", format(Sys.time(), "%Y%m%dT%H%M%SZ", tz = "UTC"))
  } else {
    directory <- directory[[1]]
  }
  dir.create(directory, recursive = TRUE, showWarnings = FALSE)
  output <- normalizePath(directory, mustWork = TRUE)
  if (identical(output, input) || startsWith(output, paste0(input, "/")) ||
      length(list.files(output, all.files = TRUE, no.. = TRUE))) {
    stop("Choose an empty output directory outside the reference data directory.")
  }

  if (!requireNamespace("curl", quietly = TRUE) ||
      !requireNamespace("digest", quietly = TRUE)) {
    stop("Install the R packages curl and digest to download the SEC sources.")
  }

  raw <- tempfile("orly-edgar-")
  dir.create(raw)
  on.exit(unlink(raw, recursive = TRUE), add = TRUE)
  urls <- c(
    submissions.json = "https://data.sec.gov/submissions/CIK0000898173.json",
    facts.json = "https://data.sec.gov/api/xbrl/companyfacts/CIK0000898173.json",
    "orly-2025.htm" = "https://www.sec.gov/Archives/edgar/data/898173/000089817326000009/orly-20251231x10k.htm"
  )
  records <- lapply(names(urls), function(name) {
    path <- file.path(raw, name)
    handle <- curl::new_handle(useragent = agent, connecttimeout = 20, timeout = 90)
    curl::curl_download(urls[[name]], path, mode = "wb", quiet = TRUE, handle = handle)
    Sys.sleep(.25)
    data.frame(file = name, url = urls[[name]],
               retrieved_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
               bytes = file.size(path), sha256 = digest::digest(file = path, algo = "sha256"))
  })
  write.csv(do.call(rbind, records), file.path(output, "sec-download-manifest.csv"),
            row.names = FALSE)

  source(file.path(chapter, "extract-orly.R"), local = TRUE)
  extract_orly(raw, output)
  files <- c("orly_history.csv", "notes.csv", "orly_xbrl_map.csv")
  equal <- vapply(files, function(f) {
    ref <- read.csv(file.path(input, f), stringsAsFactors = FALSE)
    actual <- read.csv(file.path(output, f), stringsAsFactors = FALSE)
    isTRUE(all.equal(ref, actual, tolerance = 1e-12))
  }, logical(1))
  write.csv(data.frame(file = files, matches_reference = equal),
            file.path(output, "sec-reference-comparison.csv"), row.names = FALSE)
  if (!all(equal)) stop("Refreshed tables differ from the frozen inputs. Review the output in ", output, ".")
  cat("Re-extraction matches the three frozen ORLY inputs. Output in ", output, "\n", sep = "")
}

download_orly(commandArgs(trailingOnly = TRUE))
