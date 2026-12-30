sales_programs_root <- function(module_dir) {
  if (basename(dirname(module_dir)) == "chapters") dirname(module_dir) else module_dir
}
# Shared frozen input and fixed monthly windows for chapters 9 and 10.
read_forecast_sales <- function(module_dir) {
  csv <- file.path(dirname(sales_programs_root(module_dir)), "support", "forecast-sales", "S4248SM144NCEN.csv")
  raw <- read.csv(csv, colClasses = c("character", "numeric"))
  stopifnot(identical(names(raw), c("observation_date", "S4248SM144NCEN")))
  dates <- as.Date(raw$observation_date)
  sales <- raw$S4248SM144NCEN
  stopifnot(length(dates) >= 156L, !anyNA(dates), !anyDuplicated(dates),
            identical(dates, seq(dates[1], tail(dates, 1), by = "month")),
            all(format(dates, "%d") == "01"), all(is.finite(sales) & sales > 0))
  # Retain the original 144 observations before the common 12-month test.
  tibble::tibble(symbol = "S4248SM144NCEN", date = tail(dates, 156),
                 price = tail(sales, 156))
}

forecast_windows <- function(dates) {
  stopifnot(length(dates) == 156L,
            identical(dates, seq(dates[1], tail(dates, 1), by = "month")))
  out <- list(train = dates[1:132], validation = dates[133:144],
              pretest = dates[1:144], test = dates[145:156])
  stopifnot(identical(c(out$train, out$validation), out$pretest),
            identical(c(out$pretest, out$test), dates))
  out
}

forecast_window_label <- function(dates) {
  paste(format(dates[1], "%b %Y"), "to", format(tail(dates, 1), "%b %Y"))
}

restore_nnar_state <- function(module_dir) {
  path <- file.path(dirname(sales_programs_root(module_dir)), "support", "forecast-sales", "nnar-rng-state.rds")
  assign(".Random.seed", readRDS(path), envir = globalenv())
}
