# GARCH results

This module corresponds to Chapter 11 of *Topics in Quantitative Finance:
Methods, Applications, and Judgment*. Its directory `ch03-garch` retains the original
Financial Econometrics module number; the printed book uses Chapters 9–13.

Run from the companion root with `Rscript ch03-garch/run.R`.
The script writes only results to `ch03-garch/output/`. It does not build
the book. No preceding chapter is required.

`analysis.R` is the complete ordered calculation and figure source.
`helpers.R` contains the expanding-sample re-estimation helper; `setup.R`
loads dependencies and reference paths; `output.R` exports numerical
objects and figures. All four files are part of this chapter's implementation.

| Book result | Labeled block in `analysis.R` | Output |
|---|---|---|
| Table 11.1: prices and returns | `get-garch-data` | `sp500.csv` |
| Table 11.4: Full MLE | `fit-full-garch` | `full_summary.csv` |
| Table 11.5: Full MLE daily calculation | `garch-daily-calculation` | `full_daily.csv` |
| Table 11.6: variance targeting | `fit-vt-garch` | `vt_summary.csv` |
| Table 11.7: variance-targeting daily calculation | `vt-daily-calculation` | `vt_daily.csv` |
| Table 11.8: daily comparison | `compare-daily-garch` | `daily_comparison.csv` |
| Table 11.9: estimator comparison | `compare-garch` | `comparison_tbl.csv` |
| Table 11.10: optimization audit | `compare-garch` | `optimization_audit_tbl.csv` |
| Table 11.11: parameter counts | `compare-garch` | `parameter_count_tbl.csv` |
| Table 11.12: conditional variance and volatility | `build-volatility-series` | `volatility_tbl.csv` |
| Table 11.13: twenty-day forecasts | `garch-volatility-forecast` | `forecast_tbl.csv` |
| Table 11.14: residual tests | `garch-diagnostics` | `diag_tests.csv` |
| Table 11.15: chronological split | `garch-test-data` | `sample_split.csv` |
| Table 11.16: policy losses | `garch-test-losses` | `forecast_losses.csv` |
| Table 11.17: exposure limits from a daily risk budget | `garch-exposure-decision` | `exposure_decision.csv` |
| Daily variance forecasts after the original twenty-session example | `garch-long-evaluation` | `extended_qlike.csv` and `extended_qlike_scores.csv` |
| Figure 11.1: returns | `fig-garch-returns` | `figures/fig-garch-returns.png` |
| Figure 11.2: likelihood contours | `fig-garch-vt-contour` | `figures/fig-garch-vt-contour.png` |
| Figure 11.3: historical volatility | `fig-garch-volatility` | `figures/fig-garch-volatility.png` |
| Figure 11.4: forecast and interval | `fig-garch-volatility-forecast` | `figures/fig-garch-volatility-forecast.png` |
| Figure 11.5: residual autocorrelations | `fig-garch-residual-acf` | `figures/fig-garch-residual-acf.png` |
| Figure 11.6: updated and original paths | `fig-garch-test-paths` | `figures/fig-garch-test-paths.png` |
| Figure 11.7: policy forecasts and squared returns | `fig-garch-test-proxy` | `figures/fig-garch-test-proxy.png` |

Tables 11.2 and 11.3 define parameter interpretations and notation in the book;
they are not estimated numerical outputs. Daily CSVs retain the complete
date sequence, including rows abbreviated in the printed tables.

Returns are decimals throughout estimation. Forecast plots display daily
volatility as percentages or variance as squared percentage points as
identified by their axes. `policy_scores.csv` retains unscaled MSE;
`forecast_losses.csv` reports MSE multiplied by 10^8, matching the book.

The exposure example assumes a long linear position with the S&P 500 daily
return and a USD 10,000 budget for conditional one-day profit/loss standard
deviation. `maximum_exposure` equals that budget divided by the policy's
forecast volatility in decimals. `information_date` records when each
forecast was available. Each cap concerns the final test day's single return,
not a cumulative twenty-day loss. This model-based budget is not a maximum
loss or a tail-quantile guarantee.

The first price has no return. The shifted initialization leaves the first
return without a fitted variance; its missing row is retained in supporting
objects. This explains the expected single missing-row warning when the
historical volatility plot is saved.

## Comparing results across computers

Start with the dates and the number of past observations. In
`daily_refits.csv` the variance-targeting forecast for 5 August 2020 uses
1,276 returns through 4 August. The Linux reference gives a daily volatility
of about 0.76693% after taking the square root of the forecast and multiplying
by 100. A test with R for Windows under Wine gave 0.76701%. The same inputs
and optimizer settings produced slightly different fitted parameters. The
six policies retained their ordering under each loss measure.

A different training count points to a different problem. Check the date
filter before comparing coefficients. For each day the past must end before
the return being scored. The numerical example above does not justify
ignoring a change in dates, units or the ordering of policies.
