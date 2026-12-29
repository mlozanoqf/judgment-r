## ---- pmf-financial-02 ----
# Read the archived Yahoo Finance response for Apple.
aapl_stock_prices <- pmf_read_input("tq-01")

## ---- pmf-financial-03 ----
# str function is a way to display the structure of an R object.
str(aapl_stock_prices)

## ---- pmf-financial-04 ----
# See the first observations of aapl_stock_prices.
head(aapl_stock_prices)

## ---- pmf-financial-05 ----
tail(aapl_stock_prices)

## ---- fig-pmf-asp ----
plot(aapl_stock_prices$date, aapl_stock_prices$adjusted,
     type = "l")

## ---- fig-pmf-aspif ----
plot(aapl_stock_prices$date, aapl_stock_prices$adjusted,
     type = "l", xlab = "Date", ylab = "Adjusted price (USD)",
     main = "Apple stock price", col = "blue")

## ---- pmf-financial-08 ----
SP <- pmf_read_input("tq-02")

## ---- fig-pmf-aspas ----
par(mar = c(5, 5, 2, 5))
plot(SP$date, SP$adjusted, type = "l", col = "red",
     ylab = "S&P 500 index (points)",
     xlab = "Date")
par(new = T)
plot(aapl_stock_prices$date, aapl_stock_prices$adjusted,
     type = "l", axes = F, xlab = NA, ylab = NA, cex = 1.2)
axis(side = 4)
mtext(side = 4, line = 3, "Apple adjusted price (USD)")
legend("topleft",
       legend=c("SP500", "Apple"),
       lty = 1, col = c("red", "black"))

## ---- pmf-financial-10 ----
aapl_diff = aapl_stock_prices$high - aapl_stock_prices$low

## ---- fig-pmf-astv ----
plot(aapl_stock_prices$date, aapl_diff, type = "h", xlab = "Date",
     ylab = "Daily high-low range (USD)", col = "blue")

## ---- pmf-financial-12 ----
highest_change = which.max(aapl_diff)
highest_change

## ---- pmf-financial-13 ----
# The brackets [] are used to extract a single row value.
when = aapl_stock_prices$date[highest_change]
when

## ---- pmf-financial-14 ----
top = aapl_diff[highest_change]
top

## ---- fig-pmf-astvafa ----
plot(aapl_stock_prices$date, aapl_diff, type = "h", xlab = "Date",
     ylab = "Daily high-low range (USD)", col = "blue")
# Here, we add the red point.
points(when, top, pch = 19, col = "red", cex = 1.5)

## ---- pmf-financial-16 ----
aapl_prices  <- pmf_read_input("tq-03")
# Show results.
aapl_prices

## ---- pmf-financial-17 ----
data("FANG", envir = environment())
FANG |>
    group_by(symbol) |>
    tq_transmute(select = adjusted, mutate_fun = to.monthly,
                 indexAt = "lastof")

## ---- pmf-financial-18 ----
wti_price_usd <- pmf_read_input("wti")

wti_price_usd$date <- as.Date(wti_price_usd$date)
wti_price_usd <- wti_price_usd[complete.cases(wti_price_usd), ]
# Show results.
wti_price_usd

## ---- fig-pmf-op ----
pmf_plots[["fig-pmf-op"]] <- {
ggplot(wti_price_usd, aes(date, price)) +
  geom_line() + labs(x="Date",y="WTI spot price (USD/barrel)") + theme_bw() +
  geom_hline(yintercept = 0, linetype = "dashed", color = "red")
}
pmf_plots[["fig-pmf-op"]]

## ---- pmf-financial-20 ----
subset(wti_price_usd, price < 0)

## ---- fig-pmf-uer ----
# Author-approved replacement: Federal Reserve H.10 daily USD/MXN reference.
exchange_rate <- pmf_read_input("exchange-rate")
colnames(exchange_rate) <- "USD.MXN"
plot(exchange_rate, ylab="MXN per USD", main="FRED DEXMXUS")

## ---- fig-pmf-ueradp ----
pmf_plots[["fig-pmf-ueradp"]] <- {
# Density plots.
ggplot(exchange_rate, aes(x = USD.MXN)) +
  geom_density(alpha = 0.4, fill = "red") +
  geom_hline(yintercept = 0) +
  labs(title = "FRED DEXMXUS", x = "MXN per USD", y = "Density") +
  theme(legend.position = "none", legend.title = element_blank()) +
  scale_fill_tq()
}
pmf_plots[["fig-pmf-ueradp"]]

## ---- pmf-financial-23 ----
# US nonfarm payroll employment
df <- pmf_read_input("tq-04")
# recession df (for plotting)
recessions.df = read.table(textConnection(
  "Peak, Trough
  1945-02-01, 1945-10-01
  1948-11-01, 1949-10-01
  1953-07-01, 1954-05-01
  1957-08-01, 1958-04-01
  1960-04-01, 1961-02-01
  1969-12-01, 1970-11-01
  1973-11-01, 1975-03-01
  1980-01-01, 1980-07-01
  1981-07-01, 1982-11-01
  1990-07-01, 1991-03-01
  2001-03-01, 2001-11-01
  2007-12-01, 2009-06-01
  2020-02-01, 2020-04-30"), sep = ',',
  colClasses = c('Date', 'Date'), header = TRUE)
rec3 <- filter(df, df$symbol == "PAYEMS")
my_trans <- function(in.data,transform = "pctdiff3") {
  switch(transform, logdiff  = c(NA, diff(log(in.data))),
         pctdiff3 = 100 * Delt(in.data, k = 3),
        logdiff3 = c(rep(NA, 3), diff(log(in.data), 3)))
}

df41 <- df |>
  transmute(date, PAYEMS = my_trans(price)) |>
  filter(year(date) > 1945)

## ---- fig-pmf-employment-recessions ----
pmf_plots[["fig-pmf-employment-recessions"]] <- {
ggplot(data = df41, aes(x = date, y = PAYEMS)) +
  geom_rect(data = recessions.df, inherit.aes = FALSE,
            aes(xmin = Peak, xmax = Trough,
                ymin = -Inf, ymax = +Inf),
            fill = 'black', alpha = 0.3) +
  theme_minimal() +
  geom_line(color = "red", size = 1, alpha = 0.8) +
  labs(x = "", y = "Three-month employment change (%)",
       title = "US employment growth and recessions",
       subtitle = "Shaded areas are NBER recessions",
       caption = "Source: US Bureau of Labor Statistics.
       \nRetrieved from FRED, Federal Reserve Bank of St. Louis.") +
  geom_hline(yintercept = 0) +
  theme(plot.caption = element_text(hjust = 0),
        plot.subtitle = element_text(face = "italic", size = 9),
        plot.title = element_text(face = "bold", size = 14))
}
pmf_plots[["fig-pmf-employment-recessions"]]

## ---- pmf-financial-payroll-releases ----
payroll_releases <- read.csv(file.path(pmf_data_dir, "payems-april-2020-releases.csv"),
                             stringsAsFactors = FALSE)
payroll_releases$release_date <- as.Date(payroll_releases$release_date)
payroll_date_format <- "%Y-%m-%d %H:%M"
published_at <- as.POSIXct(paste(payroll_releases$release_date, payroll_releases$release_time_et),
                           format = payroll_date_format, tz = "America/New_York")
decision_time <- as.POSIXct("2020-05-08 09:00", format = payroll_date_format,
                            tz = "America/New_York")
available_payroll <- tail(payroll_releases[published_at <= decision_time, ], 1L)
stopifnot(nrow(payroll_releases) == 2L, nrow(available_payroll) == 1L,
          length(unique(payroll_releases$reference_month)) == 1L,
          all(diff(published_at) > 0))

## ---- pmf-financial-25 ----
# Read the archived AAPL prices for the indicator example.
AAPL <- pmf_read_input("tq-05")

## ---- fig-pmf-alc ----
pmf_plots[["fig-pmf-alc"]] <- {
AAPL |>
    ggplot(aes(x = date, y = close)) + geom_line() +
    labs(y = "Closing price (USD/share)", x = "") +
    theme_tq()
}
pmf_plots[["fig-pmf-alc"]]

## ---- fig-pmf-acc ----
pmf_plots[["fig-pmf-acc"]] <- {
AAPL |>
  ggplot(aes(x = date, y = close)) +
  geom_candlestick(aes(open = open, high = high, low = low,
                       close = close)) +
  labs(y = "Price (USD/share)", x = "") +
  theme_tq()
}
pmf_plots[["fig-pmf-acc"]]

## ---- fig-pmf-accz ----
pmf_plots[["fig-pmf-accz"]] <- {
AAPL |>
  ggplot(aes(x = date, y = close)) +
  geom_candlestick(aes(open = open, high = high, low = low,
                       close = close)) +
  coord_x_date(xlim = c("2016-12-15", "2016-12-31"),
               ylim = c(28.75, 29.5)) +
  labs(y = "Price (USD/share)", x = "") +
  theme_tq()
}
pmf_plots[["fig-pmf-accz"]]

## ---- fig-pmf-a3dmac ----
pmf_plots[["fig-pmf-a3dmac"]] <- {
AAPL |>
  ggplot(aes(x = date, y = close)) +
  geom_line()  +
  geom_ma(ma_fun = SMA, n = 30, linetype = 1, size = 1.25) +
  labs(y = "Price (USD/share)", x = "") +
  theme_tq()
}
pmf_plots[["fig-pmf-a3dmac"]]

## ---- pmf-financial-30 ----
AAPL_recent <- pmf_read_input("tq-06")
AAPL_recent

## ---- fig-pmf-abbasma ----
pmf_plots[["fig-pmf-abbasma"]] <- {
AAPL |>
  ggplot(aes(x = date, y = close, open = open,
             high = high, low = low, close = close)) +
  geom_line() +
  geom_bbands(ma_fun = SMA, sd = 2, n = 30,
              linetype = 2, size = 0.5, alpha = 0.2,
              fill        = palette_light()[[1]],
              color_bands = palette_light()[[1]],
              color_ma    = palette_light()[[2]]) +
  labs(y = "Price (USD/share)", x = "") +
  theme_tq()
}
pmf_plots[["fig-pmf-abbasma"]]

## ---- pmf-complementary-indicators ----
technical_indicators <- complementary_indicators(AAPL)
technical_reading <- technical_indicators |>
  filter(date %in% as.Date(c("2016-11-30", "2016-12-15", "2016-12-30"))) |>
  select(date, close, SMA30, RSI14, OBV_million)

## ---- fig-pmf-complementary-indicators ----
pmf_plots[["fig-pmf-complementary-indicators"]] <- {
  indicator_plot <- bind_rows(
    technical_indicators |> transmute(date, Value = RSI14, Indicator = "RSI14 (0 to 100)"),
    technical_indicators |> transmute(date, Value = OBV_million, Indicator = "OBV (million shares)"))
  indicator_plot$Indicator <- factor(indicator_plot$Indicator,
    levels = c("RSI14 (0 to 100)", "OBV (million shares)"))
  ggplot(indicator_plot, aes(date, Value)) +
    geom_line(color = "#2266AA", linewidth = .65, na.rm = TRUE) +
    geom_hline(data = data.frame(Indicator = factor(rep("RSI14 (0 to 100)", 2),
      levels = levels(indicator_plot$Indicator)), Level = c(30, 70)),
      aes(yintercept = Level), color = "grey55", linetype = 2) +
    facet_wrap(~Indicator, ncol = 1, scales = "free_y") +
    labs(x = NULL, y = NULL) + theme_tq()
}
pmf_plots[["fig-pmf-complementary-indicators"]]

## ---- fig-pmf-f6dmac ----
pmf_plots[["fig-pmf-f6dmac"]] <- {
FANG |>
  filter(symbol == "META") |>
  ggplot(aes(x = date, y = close)) +
  geom_line()  +
  geom_ma(ma_fun = SMA, n = 60, linetype = 1, size = 1.25) +
  labs(y = "Price (USD/share)", x = "") +
  theme_tq()
}
pmf_plots[["fig-pmf-f6dmac"]]

## ---- pmf-financial-33 ----
FANG |>
  filter(symbol == "META") |>
  filter(date >= "2014-01-01" & date <= "2014-02-01")
