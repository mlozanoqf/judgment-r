# 2. Prices and Returns

Use `open_chapter(2)` for an editable copy. Use `start_chapter(2)` for the reference report in `output/prices-and-returns/chapter.html`.

From the project folder, in a fresh R session:

```sh
Rscript chapters/prices-and-returns/run.R
```

The current example uses META, AMZN, NFLX and GOOG over all of 2021--2025,
retaining the original four-company universe. Archived primary Yahoo chart
responses, retrieval time, URLs and SHA256 checksums are in `data/`.
Reproduction makes no new request. Returns use the provider's adjusted closes
consistently; raw OHLCV and corporate-action records remain inspectable.
The observed 2020-12-31 adjusted close initializes the first 2021 return.
It is outside the analysis period and is not an additional analysis year.
There are five complete annual and sixty complete monthly returns per company.
The annual bar figure selects 2022--2025 to preserve four bars per panel;
every cumulative path and monthly statistic uses all five years 2021--2025.
Native pipes require R 4.1 or newer; the tested reference runtime is R 4.6.2.

The complete calculation is in analysis.R; numerical helpers are in helpers.R
and ../../support/results-runtime.R. The return definitions and comparison methods
are retained while the four-company sample is updated to 2021--2025.
Default execution reads frozen primary inputs.
The saved initial RNG state records the first reference execution; no seed
search or result selection is performed. Outputs include full-precision
results.rds, source table payloads, CSVs, figures and session-info.txt.
This package reproduces results, not the book.

The Google mean-precision block reports the monthly sample mean,
standard deviation, count and conventional standard error in
`google_mean_precision`. The return-distribution figure retains the
recorded individual normal draws and adds 10,000 independent 60-return
sample means per artificial asset, saved in `simulated_sample_means`.

The `prices-and-returns-scenario-moments` block illustrates probability-weighted
moments using three hypothetical monthly returns. It saves
`scenario_return_moments` alongside the historical calculations.
