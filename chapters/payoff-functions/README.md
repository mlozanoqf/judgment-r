# 18. Payoff Functions

Use `open_chapter(18)` for an editable copy. Use `start_chapter(18)` for the reference report in `output/payoff-functions/chapter.html`.

From the project folder, in a fresh R session:

```sh
Rscript chapters/payoff-functions/run.R
```

The complete calculation is in analysis.R; numerical helpers are in helpers.R
and ../../support/results-runtime.R. The original models, parameters, seeds and
source sequence are retained. Default execution reads frozen primary inputs.
The saved initial RNG state records the first reference execution; no seed
search or result selection is performed. Outputs include full-precision
results.rds, source table payloads, CSVs, figures and session-info.txt.
This package reproduces results, not the book.

The terminal-price mesh retains all old nodes and includes exact strikes and
stock/option break-even prices. Dependent vectors use the actual mesh length.
This refines plotted kinks without changing the payoff/profit definitions.
