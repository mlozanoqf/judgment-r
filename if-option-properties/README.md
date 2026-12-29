# Options Properties

From the extracted companion-r root, in a fresh R session:

```sh
Rscript if-option-properties/run.R
```

The complete calculation is in analysis.R; numerical helpers are in helpers.R
and ../support/results-runtime.R. The original model parameters, seeds and reported scalar results are retained; the nonrandom replication development now precedes the tree. Default execution reads frozen primary inputs.
The saved initial RNG state records the first reference execution; no seed
search or result selection is performed. Outputs include full-precision
results.rds, source table payloads, CSVs, figures and session-info.txt.
This package reproduces results, not the book.

The Plotly surface matrices are transposed because their rows store stock
price, whereas Plotly's rows correspond to its y axis. Current display grids
retain every prior node and explicitly add strikes, discounted-strike knots
and payoff break-even points. Dimensions are derived from the grid lengths.
The put zoom uses a dedicated 201-point grid on [0,1]. Black-Scholes helpers
handle zero spot/strike, expiry and zero volatility before the positive-input
formula; regular values are unchanged. `bin()` validates scalar parameters,
integer steps and strict risk-neutral admissibility before allocating arrays.
For degenerate zero-maturity/zero-volatility cases use deterministic payoffs,
not this nondegenerate CRR implementation.
The 50-step early-exercise curve has a one-year maturity; the preceding
two-step numerical example has a two-year maturity. These are separate cases,
and the code comment and book caption identify the one-year curve explicitly.
No option prices were changed by that clarification.
The Parrondo comparison retains all seeds and distinguishes
a one-path illustration from the final 10,000-path distribution.

The additional Hull (2022, 11th Global Edition) checks retain this book's
original parameters, including the 12% two-state example. Public helpers add
stock/bond replication, a clearly hypothetical parity violation, CRR errors
and the American put node exercise/continuation comparison. No external
reference PDF is part of this package.

The final Parrondo plot shows empirical probability masses from the unchanged
10,000 terminal outcomes. Ten-decimal log-wealth grouping removes only
floating-point repetitions of the same discrete state, not distinct states.
### SPXW demonstration snapshot

The public Cboe DataShop Option EOD Summary demonstration archive at
<https://datashop.cboe.com/download/sample/217> supplies the 3:45 p.m.
New York snapshot on August 25, 2023. Keep the ZIP supplied by DataShop
intact and outside the repository and results package. The archive hash
checked by `spx_read_sample()` is
`981be1aafe6970e798d5be42f049e6c5b6e507f01cb1509ab513e9bc2e08da24`.
The book's review uses only the small derived summary and the figure
evaluations included here. The source quote file stays with its
provider. Follow the provider's terms for use of its sample.

From the RStudio Console at the project root, `source("start.R")` and
`prepare_sources(19)` retrieve and verify this sample in a local cache.
Use `start_chapter(19)` and `start_chapter(21)` in the same session to
rebuild the fitted surface and hedge comparison.

With that archive available locally, re-estimate and check the summary
from the companion root. The constrained fit uses `quadprog`, also
installed for the allocation chapter.

```sh
JUDGMENT_OPTION_SAMPLE=/your/path/to/the-archive.zip Rscript if-option-properties/run.R
JUDGMENT_OPTION_SAMPLE=/your/path/to/the-archive.zip Rscript if-greeks/run.R
```

The same forward and constrained price fit is used in both chapters.
The procedure never exports the quote file or the full fitted node
matrix. Without the optional variable, execution reads only the
recorded demonstration summaries and runs the earlier examples.
