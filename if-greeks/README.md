# Greeks

From the extracted `companion-r` root, run in a fresh R session:

```sh
Rscript if-greeks/run.R
```

`analysis.R` contains the complete original hypothetical case. `helpers.R`
implements the five principal Greeks, vanna and volga, signed contract aggregation,
local approximations and the cash ledger. Pricing reuses the existing
`../if-option-properties/helpers.R`; keep that module from the supplied package.
The illustrative book uses base R and the shared results runtime. The SPXW
extension below has a separate market input.

Day 0 inputs are S0=50, annual volatility=.30, continuously compounded rate=.05,
remaining maturity=.5 years, no dividends and multiplier100. Elapsed days use
ACT/365. Maturity is182.5 hypothetical calendar days; no exchange calendar or
actual quote is asserted. The options share the same maturity.

The initial position shorts ten calls and ten puts with strike50. Buying ten
calls at55 and ten puts at45 bounds terminal option payments and reduces the
magnitude of initial gamma by at least80%. Widths2.5,5,7.5,10 are compared before
selecting the widest qualifying choice. This is a finite design menu, not a claim
of globally optimal hedging. Gamma and vega are proportional here because all
options share maturity, stock price and volatility.

A common USD20,000 equity is separated from option values and cash. One USD per
contract is charged at entry and hypothetical liquidation. The fee is an assumption
of the example. The cash balance earns the stated rate; there is
no broker-specific margin model. Excess P&L subtracts the common cash benchmark.
In future scenarios the cash accrual convention remains the inception rate;
rate shocks in the scenario table occur immediately, before cash accrues.
A reserve does not remove the original short-call tail risk.

The61-point,60-day stress path is deterministic and declared in advance. It is
not market evidence or a fitted forecast. Both portfolios are held after Day0.
Every plotted point is a hypothetical close-out snapshot including one exit fee,
not a repeated actual trade. Greeks are recalculated in each state. Outputs
retain raw derivatives and full-precision values; printed one-percentage-point
vega/rho and per-day theta are display conversions. Vanna and volga use explicit
raw and scaled conventions.

The package reproduces results, not the book. It includes no external reference
PDF and no claim of CFA curriculum coverage or endorsement.

All base inputs now reside in `g_parameters`, including the central strike,
contract count, mandate, wing menu and time conventions. Candidate shocks are
separate declared scenario assumptions. The program chooses the least-cost
qualifying wing width, and fails explicitly if none meets the initial mandate.
The default still selects width 5. Four positions use three distinct strikes.
New exports reconcile state-specific gamma reductions, immediate rate curvature
and the maximum funded maturity loss. Final settlement uses the illustrative
one-dollar-per-contract charge on all forty adjusted contracts, including legs
with zero payoff. At default inputs the maximum nominal maturity loss is
USD 499.19; the shortfall against cash is USD 1,005.49. Raw values keep full
precision, while book tables apply display-only decimal formatting.
For the SPXW volatility-stress extension, use the historical
demonstration archive described in
[`../if-option-properties/README.md`](../if-option-properties/README.md).
Use `prepare_sources(21)` after `source("start.R")` in the RStudio Console,
then run `start_chapter(21)`. Alternatively, set `JUDGMENT_OPTION_SAMPLE`
to the unmodified local ZIP to rerun the
common price fit and the contract-by-contract portfolio revaluation.
Without the archive, the chapter runs its illustrative stock-option
book and reads the small recorded comparison for the SPXW example.
The SPXW result also records the October cut checks before and after
interpolation and the two-sided hedge ledger. Recalculation tests
both original volatility shocks on the two strike grids. The repair
interpolates normalized call prices between admissible anchors and
retains the stressed prices at all portfolio strikes.
