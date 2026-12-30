> Historical inputs only. The current Chapter 9 and 10 programs both read
> [the shared monthly sales series](../../../support/forecast-sales/README.md)
> and reserve October 2025 through September 2026 for testing.

# Chapter 2 reference inputs

- `fred-input.rds`: 154 FRED S4248SM144NCEN monthly wholesale-sales observations,
  January 2010--October 2022, in USD millions, not seasonally adjusted.
- `mape_updated.rds`: seven-model accuracy comparison from the current
  Chapter 1 reference run.
- `fpp3_fc.rds`: its seasonal-naive, ETS, ARIMA and NNAR forecast distributions
  and means, ten months per model. These four forecasts enter the eight-model
  equal-weight average along with the three supervised forecasts and the
  separate forecast::auto.arima benchmark.

The chronological split is 132 training months (2010--2020), twelve validation
months (2021), and ten test months (January--October 2022). Selected models
are refitted on all 144 pre-test observations. Calendar predictors are known
in advance; test sales are used for scoring after forecasts are issued.

The files match Chapter 1's frozen FRED input and reference exports.
`provenance.json` records hashes and calendar conventions. No preceding
chapter needs to be run to use these supplied inputs.

The forecasts and the eight-model membership use the recorded reference
runs. Errors stored as `error_pct` are fractions. ARIMA, the eight-model
average and the supervised models all compute errors and MAPE before any
formatting. The displayed percentage errors are multiplied by 100. The
saved fpp3 comparison also uses the unrounded scores.

The test-window ranking is descriptive of one historical sample. FRED release
availability and real-time data vintages are not reconstructed by these inputs.
