# 5. Portfolio Allocation

Use `open_chapter(5)` for an editable copy. Use `start_chapter(5)` for the reference report in `output/portfolio-allocation/chapter.html`.

From the project folder, in a fresh R session:

```sh
Rscript chapters/portfolio-allocation/run.R
```

The complete calculation is in analysis.R; numerical helpers are in helpers.R
and ../../support/results-runtime.R. The current conventions are described below; archived inputs and recorded random states are retained. Default execution reads frozen primary inputs.
The saved initial RNG state records the first reference execution; no seed
search or result selection is performed. Outputs include full-precision
results.rds, source table payloads, CSVs, figures and session-info.txt.
This package reproduces results, not the book.

The `portfolio-allocation-frontier` block computes the analytical minimum-variance
weights at the equal-weight mean using the same full-precision monthly FANG
panel. It saves the check as `fang_frontier_check` in `results.rds`. The two
equalities impose the target mean and an exact budget, with short positions
allowed. The PortfolioAnalytics objectives and constraints are unchanged.

For the separate `opt_roi2` maximum-Sharpe calculation, check the sum of
the four weights before comparing the raw mean and standard deviation
with the table. The allowed interval is 0.99 through 1.01. The Linux
reference has a total of 1.00368018. A run with R for Windows under Wine
returned 0.99964554. Both satisfy the constraint. With the risk-free
rate set to zero, a common positive scale multiplies the mean and standard
deviation by the same factor, leaving their ratio at about 0.48525722.

After `start_chapter(5)`, compare compositions at a common scale.

```r
allocation <- readRDS("output/portfolio-allocation/results.rds")
w <- allocation$opt_roi2$weights
sum(w)
w / sum(w)
r <- as.numeric(as.matrix(allocation$fang)[, names(w)] %*% w)
c(mean = mean(r), sd = sd(r), ratio = mean(r) / sd(r))
```

The normalized shares agree across those runs. The check leaves the
original weights used in the figures and calculations intact. A different
composition or an infeasible total would require further investigation.

The rebalancing example applies a minimum weight of 5% and maximum of 40% to
each of US Bonds, US Equities, Int'l Equities and Commodities. These scalar
box limits apply to all four assets. The argument `indexnum = 2` replaces the
second constraint (the existing box constraint).

The reference for the FANG random-search example is the recorded reproducible
allocation: monthly estimated return 0.02645942 and January 2017 realized
return 0.06824620. Its weights are META 0.282, AMZN 0.162, NFLX 0.074, and
GOOG 0.472; their sum of 0.99 follows the existing weight-sum tolerance.
Graph comparison markers use the FANG summary variables (opt_rand_mean/sd,
opt_roi_mean/sd and opt_naive_mean/sd), which remain available after opt_rand
and opt_roi are reused for the separate ten-stock exercise. The six-asset
plot distinguishes its own equal-weight point from the four-stock benchmark.
Historical quoted values 0.02606294 and 0.06958923 describe an earlier run;
no seed, optimization rule, frozen input or computed allocation was changed
to reproduce them.

The ten-stock extension uses 42 complete shared months, June 2012–November
2015, from its original price archive. Quarterly targets use exactly 60
monthly returns, selected explicitly through each quarter-end. The dated
target matrices are saved as `base_weights` and `box_weights`. A new target
first affects the following monthly return. Both optimized strategies use
99% of the capital at each rebalance under the original weight-sum bounds.
The remaining 1% is modeled as cash earning zero. The main evaluation starts
in January 1985 with comparable capital, and the `_full` objects retain
the 1980–2009 histories. The reported geometric return-to-risk ratio divides
CAGR by annualized standard deviation. Trade volumes sum absolute changes
in holdings of the four assets, excluding residual cash and reporting
initial purchases separately. The performance comparison is before trading costs.

The `portfolio-allocation-horizon-dispersion` block calculates the dispersion
of cumulative and average annual log growth for 1–16 years with a hypothetical
annual log-return standard deviation of 0.20 and independent annual returns.
Its plotting values are saved as `investment_horizon_dispersion`. The
historical table and rebalancing calculations use the original monthly panel.

## International equity rebalancing

The USD 100 comparison uses a 252-return covariance window and the same
four index and FX series that supply the updated VaR case. The fixed
shrinkage weight is 25%. Each trade has a fee of 10 basis points per
dollar bought or sold. The program reads the [shared index and currency
files](../value-at-risk/data/modern-market-sources.md) directly. It
does not require a prior run of Chapter 6. Each of the 95 trade dates has
one row per policy in `rebalance-audit.csv`. Compare the information date
with the trade date and reconcile the change in wealth with the fee.
