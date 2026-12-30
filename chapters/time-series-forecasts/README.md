# 9. Building and Evaluating Time Series Forecasts

Use `open_chapter(9)` for an editable copy. Use `start_chapter(9)` for the reference report in `output/time-series-forecasts/chapter.html`.

From the extracted companion root, run `Rscript chapters/time-series-forecasts/run.R`.
Supply an output directory as the first argument to keep a run separate.
The runner uses the shared FRED CSV and NNAR state under
`support/forecast-sales`. The source, date and SHA-256 are recorded there.
Training has 144 months from October 2013 to September 2025. Every method
forecasts the following twelve months from one fixed origin. Decompositions
of the full series are retrospective illustrations only.

The outputs include the month-by-month forecasts, MAPE, the fitted-model
reports, the decompositions, figures, and the ETS seasonal states used in
`ets-reconstruction.csv`. The full-precision check compares the three updated
states and twelve hand-reconstructed forecasts against the fable objects.
NNAR uses the archived random state and does not select a seed by accuracy.

`ets-test-bands.csv` pairs the 95% ETS bands and point forecasts with the
twelve observed sales, their band indicators and absolute forecast errors.

`download-data.R` can save a later FRED response to a new directory. It
validates the dates and values, and records the request and download time.
The older files under `data` document the historical edition. The current
runner uses the shared archive.
