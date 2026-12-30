# Equity beta sources and calculations

The fixed valuation date is March 31, 2026, at end of day. The estimation
sample contains 60 monthly returns dated April 2021 through March 2026,
with March 31, 2021 as the initial price date. The 36-month check uses the
same final date and the same methodology. No financial statement issued
after the valuation date is needed for the regression.

| Inputs | Source | Treatment |
|---|---|---|
| WMT, MSFT, HD and SPY daily prices and distribution events | [Yahoo Finance](https://finance.yahoo.com/), edition files retrieved 2026-12-29. See `capital_beta_sources()` for the fixed requests and [the adjustment definition](https://help.yahoo.com/kb/SLN28256.html). | USD split-adjusted closes and cash distributions. Construct a gross daily return by adding the cash distribution on the ex-date to the same day's close. Compound within each interval between common last-trading-day closes. Compare this convention with returns from the provider's adjusted close. Use the March 31 close, without the dividend adjustment, for equity capitalization. |
| Daily short-rate observations | Board of Governors H.15 via [FRED DGS1MO](https://fred.stlouisfed.org/series/DGS1MO), edition files retrieved 2026-12-29. | Use the latest nonmissing Treasury yield dated strictly before the start of each interval. Convert from percent per annum to a decimal simple accrual over the actual elapsed days on a 365-day basis. This is a proxy for a short USD return. |
| Annual risk-free proxy for the forward illustration | Board of Governors H.15 via [FRED DGS10](https://fred.stlouisfed.org/series/DGS10), edition files retrieved 2026-12-29. | The 4.30% per annum constant-maturity yield is dated March 31, 2026. The report converts that quote to an annual-effective rate using the semiannual compounding convention. The historical monthly accrual uses DGS1MO. |

[SPY](https://www.ssga.com/us/en/intermediary/etfs/state-street-spdr-sp-500-etf-trust-spy)
is an investable large-cap US equity proxy that tracks the S&P 500 Index
before fund expenses. The regression uses the fund's market prices and
cash distributions, with the fund's expense and tracking effects. The
download uses historical records available on the retrieval date. The
preparation code applies the sample cutoffs to every input, including
Treasury requests that return observations beyond the requested range.
Revisions to earlier records or changes in provider availability can
affect a future download.

The four JSON files and `treasury.csv` in `data/` supply every row used in
the regressions. Each run constructs the returns, fits both windows for
each company and computes the HC3 and lag-three Bartlett HAC estimates.
The adjusted-close series serves only as a diagnostic. The regressions
use closes and cash distributions.

The source check found 1,278 common sessions. WMT, MSFT, HD and SPY
had 21, 20, 21 and 21 dividend events, respectively, all on dates
in those sessions. The one split was Walmart's 3-for-1 on February
26, 2024. The prior and current closes in the split-adjusted series
were USD 58.52 and USD 59.60. At the decision date the closing
prices were USD 124.28, 370.17, 328.89 and 650.34, respectively.
The maximum absolute monthly differences between returns constructed
from the dividend events and the provider's adjusted-close ratios
were 0.57, 1.09, 2.56 and 0.51 basis points. Each monthly short
rate was dated one to four calendar days before the start.

After restoring the project library, run the following from the root to
compare the reported slope with a direct fit to all 60 observations.

```r
source("chapters/capital-structure/setup.R")
source(file.path(cs_module_dir, "analysis.R"))
market <- prepare_capital_beta(cs_data_dir)
fit <- lm(I(MSFT - risk_free) ~ I(SPY - risk_free), data = market$returns)
reference <- cs_beta_inputs()
results <- capital_beta_replay(reference)
hc3 <- results$estimates$MSFT$full$hc3
stopifnot(nobs(fit) == 60, abs(coef(fit)[2] - hc3[["estimate"]]) < 1e-10)
hc3
1e4 * market$adjusted_return_gap
```

For a separate study of provider revisions, `download_capital_beta()`
can retrieve observations into a separate local directory. Do not
replace the edition files. The manuscript and standard chapter command
use the bundled observations regardless of the optional download.
