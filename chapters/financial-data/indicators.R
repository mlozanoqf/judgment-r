# Additional descriptive indicators on the same archived Apple observations.
complementary_indicators <- function(prices) {
  change <- c(0, diff(prices$close))
  prices |>
    mutate(SMA30 = TTR::SMA(close, 30),
           RSI14 = as.numeric(TTR::RSI(close, n = 14)),
           OBV = cumsum(sign(change) * replace(volume, 1L, 0)),
           OBV_million = OBV / 1e6)
}
