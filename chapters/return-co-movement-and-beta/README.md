# 4. Return Co-Movement and Beta

Use `open_chapter(4)` for an editable copy. Use `start_chapter(4)` for the reference report in `output/return-co-movement-and-beta/chapter.html`.

From the project folder, in a fresh R session:

```sh
Rscript chapters/return-co-movement-and-beta/run.R
```

The complete calculation is in analysis.R; numerical helpers are in helpers.R
and ../../support/results-runtime.R. The original models, parameters, seeds and
source sequence are retained. Default execution reads frozen primary inputs.
The saved initial RNG state records the first reference execution; no seed
search or result selection is performed. Outputs include full-precision
results.rds, source table payloads, CSVs, figures and session-info.txt.
This package reproduces results, not the book.

The ten-stock and S&P 500 total-return comparison uses the same 42 complete monthly returns
from June 2012 through November 2015. The archived Yahoo response contains
AMCR prices only from 2012-05-15, so its first May return is partial; the
response also ends on 2015-12-30, before December's closing observation.
Both edge months are excluded. Every asset and the benchmark has 42 usable
observations; no missing AMCR returns are supplied to the portfolio calculation.
The unchanged requests identify the frozen source files, not the effective
estimation window. No prices are refreshed by a reader run.

The main benchmark is the USD S&P 500 (TR) index, Yahoo Finance symbol
`^SP500TR`. Dividend reinvestment is part of this index's construction, so
run the month-to-month return on its index levels with no separate dividend
adjustment. The exchange tag in the Yahoo metadata is SNP and its quoted
timezone is America/New_York. The [S&P DJI index page](https://www.spglobal.com/spdji/en/indices/equity/sp-500/)
distinguishes price return, total return and net total return; the frozen
series uses total return as defined in the
[S&P DJI Index Mathematics Methodology](https://www.spglobal.com/spdji/en/documents/methodologies/methodology-index-math.pdf).
The [daily chart response](https://query1.finance.yahoo.com/v8/finance/chart/%5ESP500TR?period1=1335830400&period2=1448928000&interval=1d)
was retrieved on 2026-12-07 UTC. Convert each of the 902 daily timestamps to
a date in America/New_York, take the last reported close in each month from
May 2012 to November 2015, and retain those 43 dates and levels in
`data/sp500tr-month-end.csv`. The CSV uses the `quote.close` field of this
total-return index. No values were inserted or forward-filled. The raw
response's SHA-256 was
`571b17d902d183c83233e2617e3f154ec907675ce6f3e724729e611b73b16612`.
The companion preserves the input to this review calculation; the provider's
and index publisher's terms control any wider redistribution.

For KLAC alone, the originally archived Yahoo `^GSPC` price benchmark
supplies a controlled comparison. This calculation holds the stock series,
42 closing dates, monthly return definition and OLS regression with
intercept fixed. Its two slopes are exported in
`klac_benchmark_comparison.csv`. The portfolios and all other market-based
results use the total-return index.

The Sharpe and beta tilts are recalculated using the existing rule: the four
highest-ranked stocks receive 10%, 20%, 30% and 40% in increasing rank order.
The equal-weight strategy remains 10% in each stock. All rankings use the
displayed historical window; the comparison is in sample. The initial USD
10,000 is located at 2012-05-31, before the first retained monthly return.
Ticker identifiers are converted to character before the multi-portfolio call
so its weight mapping and return columns use the same order. An independent
component-wealth calculation checks that the stated weights reach those assets.
The return-risk plot uses the existing ggrepel dependency to keep all ten ticker
and ratio labels readable; seed 13 controls label placement only. Both axes are
explicit annualized percentages.
The earlier MA/V example retains its separate original sample.

The `return-co-movement-and-beta-normal-equation-example` block solves the normal equations
for three hypothetical daily pairs in percentage points. The design products,
coefficients, fitted returns and residual products are saved in
`normal_equation_example`.
