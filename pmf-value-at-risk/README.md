# Value at Risk

From the extracted companion-r root, in a fresh R session:

```sh
Rscript pmf-value-at-risk/run.R
```

The complete calculation is in analysis.R; numerical helpers are in helpers.R
and ../support/results-runtime.R. The original models, parameters, seeds and
source sequence are retained. Default execution reads frozen primary inputs.
The saved initial RNG state records the first reference execution; no seed
search or result selection is performed. Outputs include full-precision
results.rds, source table payloads, CSVs, figures and session-info.txt.
This package reproduces results, not the book.

`data/dataR.txt` is the archived 502-row, seven-column input retrieved
from https://raw.githubusercontent.com/mlozanoqf/tutorial_pmf/main/dataR.txt.
The file supplies four stock indices and three exchange rates for the
case adapted from Hull (2015, chapters 22–23). Losses and allocations
use thousands of dollars. The fifth-worst-loss VaR and interpolated type-7
quantile are different retained estimates. The unrounded equal-weight normal
VaR is 217.9751; Hull's quoted 217.757 is retained as a historical textbook value.

## Rolling one-session forecasts, 2019–2026

The standard run replays the published derived tables from
`data/modern-risk.rds` and still computes the original 2008 example.
To independently rebuild the allocation and modern risk tables from input
files you can access under the data providers' terms, place the five source
files described in [the acquisition record](data/modern-market-sources.md)
in a directory and run from the companion-r root:

```sh
Rscript pmf-value-at-risk/rebuild-modern.R /path/to/inputs /path/to/output
```

The rebuild writes full-precision derived RDS objects and the per-date
forecast and trading audit tables to the chosen output directory. It keeps
the published reader outputs separate. The valuation measures combine
local exchange closes with the ECB daily reference rates. The risk window
contains 500 returns that end before the forecasted loss, omitting returns
that span more than one session in any input series. The allocations
remain fixed across risk scenarios and dates.

The reader run writes `modern_risk_march_99.csv` with the two forecasts
and the realized loss for each portfolio on 12 March 2020. The ranked
scenario losses and their observation dates are in `modern_risk_march_tail.csv`.
