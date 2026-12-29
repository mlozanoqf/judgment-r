# Equity beta sources and replay

The fixed valuation date is March 31, 2026, at end of day. The estimation
sample contains 60 monthly returns dated April 2021 through March 2026,
with March 31, 2021 as the initial price date. The 36-month check uses the
same final date and the same methodology. No financial statement issued
after the valuation date is needed for the regression.

| Inputs | Source | Treatment |
|---|---|---|
| WMT, MSFT, HD and SPY daily prices and distribution events | [Yahoo Finance](https://finance.yahoo.com/), accessed 2026-11-18. See `capital_beta_sources()` for the fixed requests and [the adjustment definition](https://help.yahoo.com/kb/SLN28256.html). | USD split-adjusted closes and cash distributions. Construct a gross daily return by adding the cash distribution on the ex-date to the same day's close. Compound within each interval between common last-trading-day closes. Compare this convention with returns from the provider's adjusted close. Use the March 31 close, without the dividend adjustment, for equity capitalization. |
| Daily short-rate observations | Board of Governors H.15 via [FRED DGS1MO](https://fred.stlouisfed.org/series/DGS1MO), accessed 2026-11-18. | Use the latest nonmissing Treasury yield dated strictly before the start of each interval. Convert from percent per annum to a decimal simple accrual over the actual elapsed days on a 365-day basis. This is a proxy for a short USD return. |
| Annual risk-free proxy for the forward illustration | Board of Governors H.15 via [FRED DGS10](https://fred.stlouisfed.org/series/DGS10), accessed 2026-11-18. | The 4.30% per annum constant-maturity yield is dated March 31, 2026. The report converts that quote to an annual-effective rate using the semiannual compounding convention. The historical monthly accrual uses DGS1MO. |

[SPY](https://www.ssga.com/us/en/intermediary/etfs/state-street-spdr-sp-500-etf-trust-spy)
is an investable large-cap US equity proxy that tracks the S&P 500 Index
before fund expenses. The regression uses the fund's market prices and
cash distributions, with the fund's expense and tracking effects. The
download uses historical records available on the retrieval date. The
preparation code applies the sample cutoffs to every input, including
Treasury requests that return observations beyond the requested range.
Revisions to earlier records or changes in provider availability can
affect a future download.

The companion's compact statistical reference `data/beta-reference.rds` contains
(X'X), (X'y), (y'y) and the HC3 and lag-three Bartlett HAC residual-score
cross products for each fitted window. These aggregates reproduce the
reported coefficients and covariance estimates. The snapshot also
records the regression diagnostics calculated from the raw rows.

The source check found 1,278 common sessions. WMT, MSFT, HD and SPY
had 21, 20, 21 and 21 dividend events, respectively, all on dates
in those sessions. The one split was Walmart's 3-for-1 on February
26, 2024. The prior and current closes in the split-adjusted series
were USD 58.52 and USD 59.60. At the decision date the closing
prices were USD 124.28, 370.17, 328.89 and 650.34, respectively.
The maximum absolute monthly differences between returns constructed
from the dividend events and the provider's adjusted-close ratios
were 0.57, 1.09, 2.56 and 0.52 basis points. Each monthly short
rate was dated one to four calendar days before the start.

Replay from the `companion-r` directory without network access.

```r
source("ch06-capital-structure/beta.R")
reference <- readRDS("ch06-capital-structure/data/beta-reference.rds")
results <- capital_beta_replay(reference)
results$estimates$MSFT$full$hc3
```

To run the entire financing chapter with individual observations, use
`source("start.R")`, `prepare_sources(16)` and `start_chapter(16)` in the
same R session. The helper selects the source directory through
`CAPITAL_BETA_RAW_DIR`. The program rebuilds the regressions and uses the
newly estimated coefficients in the tables and figures. It stops if
the fitted quantities disagree with the edition. The run log separately
reports changes in the adjusted-close diagnostic, in basis points.
That series is a cross-check. Only closes and distributions enter the fits.

To reconstruct the full calculation from source, use a local cache for
data the provider permits you to access. Keep that cache outside the
companion. The optional source download needs the `curl` package, and
row-level reconstruction uses `jsonlite` and `lmtest`. Set
`CAPITAL_BETA_RAW_DIR` to use an existing cache. Where a local network
requires a specific certificate bundle, `CURL_CA_BUNDLE` can identify
that bundle while retaining certificate verification.

```r
raw <- capital_beta_raw_dir()
download_capital_beta(raw)
fresh <- capital_beta_snapshot(raw)
fit_fields <- setdiff(names(reference), "adjusted_return_gap")
all.equal(fresh[fit_fields], reference[fit_fields], tolerance = 1e-12)
1e4 * (fresh$adjusted_return_gap - reference$adjusted_return_gap)
```

The second line of output compares the adjusted-close check in basis
points. In two downloads on the retrieval date the largest absolute
change in that check was below 0.002 basis points, while all fitted results
and other snapshot fields matched. The cache retains the provider's
original responses, subject to the applicable terms for access and use.
The companion distributes the code and statistical aggregates.
