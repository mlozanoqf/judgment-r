# Shared market marks for the allocation and tail-risk comparisons.
market_price_names <- c("DJIA", "FTSE 100", "CAC 40", "Nikkei 225")
market_forex_names <- c("USD", "GBP", "JPY")
market_date_limit <- as.Date("2026-11-30")

read_market_close <- function(file, expected_symbol, column) {
  chart <- jsonlite::fromJSON(file, simplifyVector = FALSE)$chart$result[[1L]]
  stopifnot(identical(chart$meta$symbol, expected_symbol))
  dates <- as.Date(as.POSIXct(unlist(chart$timestamp), origin = "1970-01-01", tz = "UTC"),
                   tz = chart$meta$exchangeTimezoneName)
  values <- vapply(chart$indicators$quote[[1L]]$close,
                   function(value) if (is.null(value)) NA_real_ else value, numeric(1))
  stopifnot(length(values) == length(dates), !anyNA(dates))
  series <- data.frame(date = dates, close = values)
  names(series)[2L] <- column
  series
}

read_market_panel <- function(directory) {
  files <- c("dow.json", "ftse.json", "cac.json", "nikkei.json")
  symbols <- c("^DJI", "^FTSE", "^FCHI", "^N225")
  index_quotes <- Map(read_market_close, file.path(directory, files), symbols, market_price_names)
  rates <- utils::read.csv(unz(file.path(directory, "ecb.zip"), "eurofxref-hist.csv"),
                          na.strings = "N/A")
  rates$date <- as.Date(rates$Date)
  stopifnot(!anyNA(rates$date))
  rate_series <- lapply(market_forex_names, function(currency) rates[c("date", currency)])
  series <- lapply(c(index_quotes, rate_series), function(x) {
    x <- x[!is.na(x[[2L]]) & x$date >= as.Date("2017-01-01") & x$date <= market_date_limit, ]
    x <- x[order(x$date), ]
    stopifnot(nrow(x) > 1L, !anyDuplicated(x$date), all(is.finite(x[[2L]]) & x[[2L]] > 0))
    x
  })

  marks <- Reduce(function(x, y) merge(x, y, by = "date"), series)
  values <- as.matrix(marks[market_price_names])
  values[, 2L] <- values[, 2L] * marks$USD / marks$GBP
  values[, 3L] <- values[, 3L] * marks$USD
  values[, 4L] <- values[, 4L] * marks$USD / marks$JPY
  row_count <- nrow(marks)
  returns <- values[-1L, , drop = FALSE] / values[-row_count, , drop = FALSE] - 1
  valid <- Reduce(`&`, lapply(series, function(s) diff(match(marks$date, s$date)) == 1L))
  calendar <- data.frame(start = marks$date[-row_count], date = marks$date[-1L],
                         one_session = valid)

  coverage <- do.call(rbind, lapply(unname(series), function(s) {
    data.frame(series = names(s)[2L], first = min(s$date), last = max(s$date), rows = nrow(s))
  }))
  list(calendar = calendar, returns = returns, coverage = coverage)
}
