# Optional fresh public FRED download; the common frozen archive is never overwritten.
# From the project folder: Rscript --vanilla chapters/time-series-forecasts/download-data.R [new-dir] [cutoff]
args <- commandArgs(trailingOnly = TRUE)
destination <- if (length(args)) args[1] else file.path(
  "time-series-forecasts", "refreshed", format(Sys.time(), "%Y%m%d-%H%M%S", tz = "UTC"))
cutoff <- if (length(args) >= 2L) as.Date(args[2]) else as.Date("2026-11-30")
stopifnot(!is.na(cutoff), !file.exists(destination), !dir.exists(destination))
url <- paste0("https://fred.stlouisfed.org/graph/fredgraph.csv?",
              "id=S4248SM144NCEN&cosd=2010-01-01&coed=", cutoff)
download <- tempfile(fileext = ".csv")
download.file(url, download, mode = "wb", quiet = TRUE)
raw <- read.csv(download, colClasses = c("character", "numeric"))
stopifnot(identical(names(raw), c("observation_date", "S4248SM144NCEN")))
dates <- as.Date(raw$observation_date)
stopifnot(length(dates) >= 156L, !anyNA(dates), max(dates) <= cutoff,
          identical(dates, seq(dates[1], tail(dates, 1), by = "month")),
          all(is.finite(raw$S4248SM144NCEN) & raw$S4248SM144NCEN > 0))
dir.create(destination, recursive = TRUE)
stopifnot(file.copy(download, file.path(destination, "S4248SM144NCEN.csv")))
writeLines(c(paste("URL:", url), paste("Retrieved UTC:", format(Sys.time(), tz = "UTC", usetz = TRUE)),
             paste("Last published month in response:", format(max(dates), "%Y-%m"))),
           file.path(destination, "provenance.txt"))
