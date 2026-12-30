# 6. Value at Risk

Use `open_chapter(6)` for an editable copy. Use `start_chapter(6)` for the reference report in `output/value-at-risk/chapter.html`.

From the project folder, in a fresh R session:

```sh
Rscript chapters/value-at-risk/run.R
```

The complete calculation is in analysis.R; numerical helpers are in helpers.R
and ../../support/results-runtime.R. The original models, parameters, seeds and
source sequence are retained. Default execution reads frozen primary inputs.
The saved initial RNG state records the first reference execution; no seed
search or result selection is performed. Outputs include full-precision
results.rds, source table payloads, CSVs, figures and session-info.txt.
This package reproduces results, not the book.

`data/dataR.txt` is the archived 502-row, seven-column input retrieved
from [the tutorial](https://github.com/mlozanoqf/tutorial_pmf/blob/297d4f1b943f40d692f183d24cb8cd01f4b76b57/dataR.txt).
The file supplies four stock indices and three exchange rates for the
case adapted from Hull (2015, chapters 22–23). Losses and allocations
use thousands of dollars. The fifth-worst-loss VaR and interpolated type-7
quantile are different retained estimates. The normal VaR with equal observation
weights is approximately 217.9751 in USD thousands. Hull's quoted 217.757 is retained as a historical textbook value.

## Rolling one-session forecasts, 2019–2026

The standard run reads `dataR.txt` and the five [market files](data/modern-market-sources.md)
in this folder. All six come with the project. Run `source("start.R")` and
`start_chapter(6)` from the project root. The program estimates the two
allocations' losses from the raw closes and ECB rates. It writes
`daily-risk-audit.csv` with 1,571 forecast dates for each of two portfolios
and two confidence levels. For any row, check that the last return in
the 500-return window ends before the forecast date. The original and
minimum-variance weights are held fixed throughout the exercise.

To examine just the international market comparison in both chapters,
run the following from the project root with the R library restored.

```sh
Rscript chapters/value-at-risk/rebuild-modern.R chapters/value-at-risk/data output/market-audit
```

This writes both trade and daily forecast records, with separate summary
objects for comparison. The standard runs never load these outputs.

The valuation measures combine
local exchange closes with the ECB daily reference rates. The risk window
contains 500 returns that end before the forecasted loss, omitting returns
that span more than one session in any input series. The allocations
remain fixed across risk scenarios and dates.

The reader run writes `modern_risk_march_99.csv` with the two forecasts
and the realized loss for each portfolio on 12 March 2020. The ranked
scenario losses and their observation dates are in `modern_risk_march_tail.csv`.
