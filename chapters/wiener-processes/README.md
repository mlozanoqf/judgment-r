# 20. Wiener Processes

Use `open_chapter(20)` for an editable copy. Use `start_chapter(20)` for the reference report in `output/wiener-processes/chapter.html`.

From the project folder, in a fresh R session:

```sh
Rscript chapters/wiener-processes/run.R
```

The complete calculation is in analysis.R; numerical helpers are in helpers.R
and ../../support/results-runtime.R. The models, annual drift/volatility parameters,
seeds and source sequence are retained; the approved time-grid correction is
described below. Default execution reads frozen primary inputs.
The saved initial RNG state records the first reference execution; no seed
search or result selection is performed. Outputs include full-precision
results.rds, source table payloads, CSVs, figures and session-info.txt.
This package reproduces results, not the book.

The author-approved T06 correction uses a half-year horizon and 180 Euler
steps in both geometric Brownian examples: dt = 0.5/180 = 1/360 year. Time axes
run from zero to 0.5 years. The analytical terminal bounds are computed from
the continuous-time lognormal model with S0 = 40, mu = 0.16 and sig = 0.2;
both figures use those same bounds instead of manually entered lines.
The first 100-path illustration retains seed 10101010; its paths change from
the old 1/365 grid. The second illustration retains seed 3 and its 1,000
paths and coverage are unchanged. Euler remains a finite-step approximation;
the analytical bounds describe the continuous-time terminal distribution.

Additional GBM comparisons use `hull_paired_gbm()` (seed 20261108, 20,000
independent paths, grids 12/60/180/360) and `hull_option_mc()` (seed 20261109,
100,000 exact terminal Q draws). Each local seeded calculation restores the
caller's RNG kind and state. Common Brownian increments pair Euler/exact and
coarse/fine paths. Price, dispersion, estimator SE and discretization bias are
stored separately. Existing 1,000-path results and their seed3 are unchanged.
The exact-transition coverage diagnostic reuses those seed3 shocks.
This module loads the existing pricing functions from
`../options-properties/helpers.R`; keep that folder from the supplied
companion package. No private manuscript source or reference PDF is required.

The initial Wiener plot now explicitly adds time zero without changing the
10,000 increments. Multi-panel examples save and restore par settings. The
weekly table is this book's own seed-19256 ten-week Euler path; Week0 and all
eleven prices are explicit. It is not a reproduction of a Hull table.
Coverage uses actual matrix dimensions and active S0/mu/sig/TT parameters.
The paired helper accepts those physical parameters explicitly; its default
simulation results are preserved. The supplied plain .R files are the complete
source to use when copying fragments from a PDF viewer is unreliable.

The `wiener-processes-call-implied-volatility` block inverts the European call
formula for an illustrative premium of 6.50 dollars. The calculation uses
the existing `c.bs()` boundary at zero volatility, brackets the root and
checks the full-precision repricing. The result is `call_implied_volatility`.

The barrier-call example uses conditional GBM paths with the same terminal
price. `barrier_mesh` preserves the observations and classifications on both
monitoring grids. Run the chapter to reconstruct the prices from seed 19256.

The heat equation figure uses `heat_profile()` for both the rod and the
European call. The table `heat_prices` compares two grid spacings with
`c.bs()`. Open the table with `open_result()` and run the full exercise.
Then change only `sigma` from 0.30 to 0.15 and rerun it. Compare the
call prices and the number of time steps. Why does halving volatility
divide the diffusivity by four? In the figure exercise the same edit
affects the call curves while the temperature curves stay fixed.
