# What each chapter recomputes

A snapshot of dated observations is a starting point. A saved estimate
already contains some of the work. To tell them apart, ask which inputs
would have to change to fit a different model or to move the end of the
sample. This inventory describes the calculations in the reader project.
It covers the introduction and 21 chapters in 20 programs.

## From data to results

| Chapter | Starting point and calculation |
|---|---|
| [Introduction](chapters/introduction/README.md) | The archived CRAN catalogue supplies the package records for the historical count. A live query would count a different catalogue. |
| [1. Financial Data](chapters/financial-data/README.md) | Dated market and economic observations, including the payroll release comparison. The program constructs ranges and indicators. |
| [2. Prices and Returns](chapters/prices-and-returns/README.md) | Four Yahoo responses include the preceding December close. The program computes returns, wealth and the simulated distributions. |
| [3. Robotrader](chapters/robotrader/README.md) | Apple observations supply features and trade returns. The forest is fitted again. The separate reference file checks the dates, votes and account paths after calculation. |
| [4. Return Co-Movement and Beta](chapters/return-co-movement-and-beta/README.md) | Provider observations and month-end total-return index levels supply the return comparisons and beta estimates. |
| [5. Portfolio Allocation](chapters/portfolio-allocation/README.md) | Archived prices supply the earlier allocation cases. The international extension uses four Yahoo files and the ECB ZIP in Chapter 6. It estimates covariance matrices and computes trades and fees. |
| [6. Value at Risk](chapters/value-at-risk/README.md) | The original panel supplies 502 rows. The program estimates the 2008 weights and rebuilds the international price calendar, losses, VaR and expected shortfall from the five shared files. |
| [7. Blockchain](chapters/blockchain/README.md) | An illustrative ledger and message bytes supply the examples. Fresh keys, signatures and ciphertext may differ. Verify the balances, checks and recovered message. |
| 8. Conclusion to Financial Modeling | The conclusion reuses the trade, loss and ledger results of Chapters 3, 6 and 7. It has no separate program. |
| [9. Building and Evaluating Time Series Forecasts](chapters/time-series-forecasts/README.md) | The monthly sales CSV and an initial random state supply the forecast exercise. The models are fitted at the specified origin. |
| [10. Time Series Forecasting: Validation and Ensembles](chapters/validation-and-ensembles/README.md) | The same sales observations supply the validation blocks, refits and test. The program does not read the old saved forecasts in its data folder. |
| [11. GARCH Volatility Forecasting](chapters/garch-volatility/README.md) | Daily index levels supply returns, estimation and forecast evaluation. |
| [12. Time-Series Evidence on Linear Factor Models](chapters/linear-factor-models/README.md) | The archived factor and portfolio ZIP files and fund observations supply the time-series regressions. The code reads the published portfolio returns. It does not build the provider's portfolios from individual securities. |
| [13. Cross-Sectional Tests of Linear Factor Models](chapters/linear-factor-models/README.md) | The same execution as Chapter 12 carries the estimated exposures into the second pass and uses monthly observations for the moment conditions. |
| [14. Financial Management: Investment, Incentives, and Control](chapters/financial-management/README.md) | The program computes operating cash, project comparisons, payoffs and choices from the stated examples. |
| [15. Valuing Cash Flows for Financial Decisions](chapters/valuing-cash-flows/README.md) | Contract terms, case assumptions and a dated Treasury curve row supply the cash-flow calculations. The published yield curve is an input. |
| [16. Capital Structure and the Cost of Financing](chapters/capital-structure/README.md) | Financing inputs include dated extracts from filings and the published sector benchmark. The program builds returns from the underlying prices, distributions and Treasury observations and fits the 60- and 36-month regressions. |
| [17. Business Valuation and Acquisition Decisions](chapters/business-valuation/README.md) | The valuation starts from extracted financial statements, dates, comparable transactions, market observations and scenarios. [Source notes](chapters/business-valuation/data/ORLY-SOURCES.md) describe a separate SEC extraction check. It requires a contact identity. |
| Introduction to Option Pricing | Reading only. There is no separate program. |
| [18. Payoff Functions](chapters/payoff-functions/README.md) | Contract terms and price grids supply the payoff calculations. |
| [19. Options Properties](chapters/options-properties/README.md) | The program prices the illustrative contracts and builds the trees. The SPXW extension refits the Cboe sample in the project. |
| [20. Wiener Processes](chapters/wiener-processes/README.md) | The specified dynamics, random states and common shocks generate simulated paths and prices. |
| [21. Greeks](chapters/greeks/README.md) | The illustrative positions supply the Greeks and revaluations. The SPXW hedge comparison rebuilds the fit and stress scenarios from the same Cboe sample as Chapter 19. |

## Follow a forecast from the input files

Open the project, restore the library and run these lines in the RStudio Console.

```r
source("start.R")
check_inputs(6)
start_chapter(6)
audit <- read.csv("output/value-at-risk/daily-risk-audit.csv")
subset(audit, date == "2020-03-12" & level == .99 & portfolio == "Original weights")
```

The last return in the estimation window ends on March 11. The March 12
loss is an outcome. With 500 prior losses, the empirical 99% threshold is
the sixth largest and expected shortfall averages the five largest. That
distinction matters when comparing the forecast with the older
fifth-worst convention in the 2008 exercise.

For a direct calculation from quotes, use a fresh session in the same project.

```r
source("chapters/value-at-risk/market-panel.R")
source("chapters/value-at-risk/modern.R")
folder <- "chapters/value-at-risk/data"
panel <- read_market_panel(folder)
returns <- panel$returns[panel$calendar$one_session, ]
dates <- panel$calendar$date[panel$calendar$one_session]
i <- match(as.Date("2020-03-12"), dates)
weights <- historical_risk_weights(file.path(folder, "dataR.txt"))
loss <- -10000 * drop(returns %*% weights[, "Original weights"])
prior <- sort(loss[(i - 500):(i - 1)], decreasing = TRUE)
c(VaR = prior[6], ES = mean(prior[1:5]), realized = loss[i])
```

In thousands of US dollars, the three amounts are approximately 219.32,
385.91 and 983.17. For a different risk exposure, use the second column of
`weights` and compare the same date. In Chapter 5, use `rebalance-audit.csv`
to trace each policy from the information date to the trade and its fee.

## Re-estimate the additional market examples

The [chapter commands](README.md#rebuild-the-additional-market-examples-from-provider-records)
run the fits from the local files. To inspect the observations directly,
start at the project root after restoring the library.

```r
source("chapters/capital-structure/setup.R")
market <- prepare_capital_beta(cs_data_dir)
stopifnot(nrow(market$returns) == 60L,
          all(market$returns$rate_date < market$returns$interval_start))
source("chapters/options-properties/spx-sample.R")
sample_file <- "chapters/options-properties/data/cboe-2023-08-25.zip"
quotes <- spx_read_sample(sample_file)
stopifnot(nrow(quotes$pairs) == 81L, all(table(quotes$pairs$expiration) == 27L))
```

The Treasury quote for each return must precede the beginning of its
interval. The options have 27 matched call and put strikes in each of
three expirations. These checks use the rows before any regression or
surface fit. See the [beta example](chapters/capital-structure/beta-sources.md)
for a direct comparison with a regression fitted in R.
