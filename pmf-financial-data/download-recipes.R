# Original provider recipes for inspection and optional new retrieval.
# Existing frozen inputs are not overwritten. Oanda is retained here as the historical recipe.
# The author-approved current FX example uses the FRED recipe documented in data/README.md.
original_tq_requests <- list(
  tq_01 = quote(tq_get("AAPL")), 
  tq_02 = quote(tq_get("^GSPC")), 
  tq_03 = quote(tq_get("AAPL", get = "stock.prices",
                       from = " 1990-01-01")), 
  tq_04 = quote(tq_get("PAYEMS", get = "economic.data", from = "1948-01-01")), 
  tq_05 = quote(tq_get("AAPL", get = "stock.prices", from = "2015-09-01",
               to = "2016-12-31")), 
  tq_06 = quote(tq_get("AAPL", get = "stock.prices",
                      from = "2016-12-30", to = "2017-01-12"))
)

original_oanda_request <- quote(quantmod::getSymbols("USD/MXN",src="oanda",auto.assign=FALSE))

original_wti_request <- function() {
# See https://fred.stlouisfed.org/series/DCOILWTICO
wti_price_usd <- tryCatch({
  wti_price_raw <- quantmod::getSymbols("DCOILWTICO",
                                        src = "FRED",
                                        auto.assign = FALSE)

  data.frame(
    date = as.Date(rownames(as.data.frame(wti_price_raw))),
    price = as.numeric(wti_price_raw[, 1])
  )
}, error = function(e) {
  # Stored excerpt from FRED/ALFRED DCOILWTICO around April 2020.
  read.csv(text = "date,price
2020-02-21,53.36
2020-02-24,51.36
2020-02-25,49.78
2020-02-26,48.67
2020-02-27,47.17
2020-02-28,44.83
2020-03-02,46.78
2020-03-03,47.27
2020-03-04,46.78
2020-03-05,45.90
2020-03-06,41.14
2020-03-09,31.05
2020-03-10,34.47
2020-03-11,33.13
2020-03-12,31.56
2020-03-13,31.72
2020-03-16,28.96
2020-03-17,26.96
2020-03-18,20.48
2020-03-19,25.09
2020-03-20,19.48
2020-03-23,23.33
2020-03-24,21.03
2020-03-25,20.75
2020-03-26,16.60
2020-03-27,15.48
2020-03-30,14.10
2020-03-31,20.51
2020-04-01,20.28
2020-04-02,25.18
2020-04-03,28.36
2020-04-06,26.21
2020-04-07,23.54
2020-04-08,24.97
2020-04-09,22.90
2020-04-13,22.36
2020-04-14,20.15
2020-04-15,19.96
2020-04-16,19.82
2020-04-17,18.31
2020-04-20,-36.98
2020-04-21,8.91
2020-04-22,13.64
2020-04-23,15.06
2020-04-24,15.99
2020-04-27,12.17
2020-04-28,12.40
2020-04-29,15.04
2020-04-30,19.23
2020-05-01,19.72
2020-05-04,20.47
2020-05-05,24.56
2020-05-06,23.88
2020-05-07,23.68
2020-05-08,24.73
2020-05-11,24.02
2020-05-12,25.76
2020-05-13,25.37
2020-05-14,27.40
2020-05-15,29.44
2020-05-18,31.83")
})

wti_price_usd$date <- as.Date(wti_price_usd$date)
wti_price_usd <- wti_price_usd[complete.cases(wti_price_usd), ]
# Show results.
wti_price_usd
 wti_price_usd
}
