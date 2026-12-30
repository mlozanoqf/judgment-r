# Stable company colours for price, return and density figures.
equity_company_colors <- c(AMZN = "#333F50", GOOG = "#C83D3A",
                           META = "#008782", NFLX = "#85643A")

# Frozen primary Yahoo responses; no live request is made during reproduction.
read_equity_history <- function(directory) {
  manifest <- jsonlite::read_json(file.path(directory, "provider-manifest.json"),
                                  simplifyVector = FALSE)
  prices <- dplyr::bind_rows(lapply(manifest$files, function(entry) {
    path <- file.path(directory, entry$file)
    stopifnot(identical(digest::digest(file = path, algo = "sha256"), entry$sha256))
    response <- jsonlite::read_json(path, simplifyVector = FALSE)$chart$result[[1]]
    quote <- response$indicators$quote[[1]]
    number <- function(x) vapply(x, function(v) if (is.null(v)) NA_real_ else
      as.numeric(v), numeric(1))
    tibble::tibble(symbol = entry$symbol,
      date = as.Date(format(as.POSIXct(as.numeric(unlist(response$timestamp)),
        origin = "1970-01-01", tz = "UTC"), tz = "America/New_York", "%Y-%m-%d")),
      open = number(quote$open), high = number(quote$high), low = number(quote$low),
      close = number(quote$close), volume = number(quote$volume),
      adjusted = number(response$indicators$adjclose[[1]]$adjclose))
  })) |>
    dplyr::filter(date >= as.Date("2020-12-31"), date <= as.Date("2025-12-31")) |>
    dplyr::arrange(symbol, date)
  stopifnot(nrow(prices) == 4L * 1256L, !anyDuplicated(prices[c("symbol", "date")]),
    all(is.finite(prices$adjusted)), all(prices$adjusted > 0),
    all(table(prices$symbol) == 1256L))
  prices
}

# A genuine observed previous year/month end supplies every denominator.
equity_period_returns <- function(prices, period = c("yearly", "monthly")) {
  period <- match.arg(period)
  prices |>
    dplyr::mutate(period = format(date, if (period == "yearly") "%Y" else "%Y-%m")) |>
    dplyr::group_by(symbol, period) |>
    dplyr::slice_tail(n = 1) |>
    dplyr::ungroup() |>
    dplyr::arrange(symbol, date) |>
    dplyr::group_by(symbol) |>
    dplyr::mutate(period_return = adjusted / dplyr::lag(adjusted) - 1) |>
    dplyr::filter(date >= as.Date("2021-01-01")) |>
    dplyr::select(symbol, date, period_return)
}
