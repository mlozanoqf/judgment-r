# 10. Time Series Forecasting: Validation and Ensembles

Use `open_chapter(10)` for an editable copy. Use `start_chapter(10)` for the reference report in `output/validation-and-ensembles/chapter.html`.

From the extracted companion root, run `Rscript chapters/validation-and-ensembles/run.R`.
An optional first argument sets the output directory. The run reads the exact
same FRED CSV as chapter 9 from `support/forecast-sales` and builds all forecasts
at the permitted origins. The old forecasts stored under `data` are historical.

- Single-block illustration: train October 2013–September 2024 (132
  observations), then use October 2024–September 2025 for validation only.
- Historical selection: expanding samples with September 2019 through
  September 2024 origins, each followed by twelve nonoverlapping forecast
  months. The first origin uses the declared starter settings. Later
  origins learn from completed blocks, with no access to their own outcomes
  while choosing settings or combination membership.
- Refit: October 2013–September 2025 (144 observations).
- Common test: October 2025–September 2026 (12 observations).

The tree uses the stated cp grid and minimizes pooled validation RMSE.
For each network candidate, compute pooled RMSE for each of the five
initializations and average these RMSEs for selection. The selected
candidate averages its monthly forecasts across those starts at each
origin. Scaling statistics come from the corresponding fitting window.

The results archive contains the validation forecasts and the individual
scores, tuning results, candidate addition log, frozen memberships, test
predictions and scores, and figures. `historical_origins.csv` records the
last score month permitted for each decision along with the selected
settings and RMSEs. `historical_predictions.csv` retains forecast months,
historical forecasts for the eight eligible methods, and the two average
forecasts when available. The signed error is actual minus predicted.
The combined forecasts use equal weights; the member selection uses the
validation data and the test is reserved for the final comparison. The single
frozen vintage represents a retrospective observation-month design.

## What the sign requirement changes

Start with `pair_errors.csv`. In the twelve-month illustration, compare
`opposite` with `smaller_than_ets`. A change of sign and a reduction in the
size of the error answer different questions. To recover the pair's RMSE
take the square root of the mean of `pair^2`.

`sign_comparison.csv` repeats the membership search on the historical
forecasts with and without the majority requirement. The settings of the
eight forecasts at each origin stay fixed. `selection_rmse` uses the
months already available to the search. `next_rmse` scores the subsequent
twelve months with membership fixed. It stays empty in September 2025
because the comparison stops before the test. `next_block_scores.csv`
pools the squared errors of the five following blocks, weighting each
month equally. The two assessments overlap and should never be stacked.

`budget_errors.csv` keeps all twelve test months under the original rule.
Sum the signed errors to check the error in total sales. Sum
`share_squared_error` over `all_above` to see how much of the selected
average's squared error came from months when every member was too high.
None of these diagnostics changes the forecasts.

## Check a run on another platform

Compare the dates, the inputs and the choices before interpreting small
differences in forecast errors. The reference run used R 4.6.2 on Linux.
A second run using R 4.6.2 for Windows under Wine agreed on the choices.
The single-block illustration selects `cp = 0.02` and network size 5 with
decay 0.01. At the final origin, the six completed blocks select
`cp = 0.001` and network size 1 with decay 0.01. Both select the
eight-member average. The settings and membership at each historical
origin also agreed across platforms. The test RMSE of the average was
674.837226767069 on Linux and
674.837243525981 in the Windows run, in USD millions. Both give 674.84
at two decimals. The ranking by test RMSE was unchanged.

The strict check uses the Windows reference on Windows and the Linux
reference elsewhere. It prints the reference and measured RMSE. Both
checks use the same tolerance of 0.000001 million USD.
It also matters which intermediate result you inspect. For example, the
network with five hidden units and zero penalty had a mean validation
RMSE of 1,155.84 on Linux and 1,169.54 in the Windows run. The two runs
agreed on the winning configuration. Fixed seeds and package versions
alone cannot guarantee identical numerical optimization across systems.
Keep the seeds, grid and test dates fixed when investigating a difference.
