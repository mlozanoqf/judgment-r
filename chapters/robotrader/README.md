# 3. Robotrader

Use `open_chapter(3)` for an editable copy. Use `start_chapter(3)` for the reference report in `output/robotrader/chapter.html`.

This module reproduces two daily signal methods under two execution policies:

| Signal method | Keep shares until the target changes | Close after every session |
|---|---|---|
| SMA11 | SMA11 — Hold until reversal | SMA11 — Intraday |
| Three-input random forest | Random Forest — Hold until reversal | Random Forest — Intraday |

The four configurations are long/short. Gross and net are separate accounts
for each configuration, not additional signal models. The default run is
offline and fits the selected forest once using 300 training observations;
it does not merely load saved predictions. The same 100 evaluation sessions,
features, seed and votes are used for both forest execution policies.

## Run the chapter

Download and extract the complete project folder, including `environment`
and this module's `data` folder. Use the software installation instructions in
the root README. Open the project folder as your working directory and run:

```sh
Rscript chapters/robotrader/run.R
```

An optional first argument selects another output directory. Use an empty
output directory for a fresh set of exports:

```sh
Rscript chapters/robotrader/run.R /path/to/my-results
```

For interactive work in a fresh R session, from the same root:

```r
source("chapters/robotrader/setup.R")
source("chapters/robotrader/analysis.R")
```

`analysis.R` constructs the frozen inputs, signals and fitted forest, retains
the previous calculations as history, then sources `four-policies.R` to build
the common accounts and current tables and figures. `accounting.R` implements
the cash/share ledger and account-display calculations. `helpers.R` contains
rolling inputs, tree tracing, timing checks and other reusable operations.
The chapter's printed extracts come from these executable files.

The verified runtime uses R 4.6.2 and randomForest 4.7-1.2. Direct dependencies
are dplyr, tibble, ggplot2, randomForest, jsonlite, digest and scales. The root
`environment` records their versions and restoration instructions. Linux x86_64
is the platform tested here; installing R and restoring packages are separate
steps. No manuscript files, private absolute paths or another chapter's objects
are needed to run this module.

## Frozen data and exact sample

`data/AAPL-yahoo-response.json` contains the Yahoo response retrieved on
7 November 2026, with historical OHLCV observations and dividend events.
Its 2,225 observations run from 2 January 2018 to 6 November 2026.
`provider-manifest.json` records the actual URL, retrieval time and SHA-256.
The reader run verifies the bytes and selects the same 421 raw sessions from
4 August 2023 to 8 April 2025. It retains 420 sessions beginning 7 August after
constructing the first close-to-close return. Later rows of the larger archive
are excluded before feature creation. Prices are unadjusted quote OHLC fields;
adjusted close is not used.

The 300 training rows run from 5 September 2023 through 11 November 2024.
The 100 evaluation rows run from 12 November 2024 through 8 April 2025.
Initialization history supplies the eleven previous closes needed by SMA11
and the twenty previous volumes needed by the forest. It is not extra training
or evaluation data. The date filters are explicit rather than a percentage split.
The regime and specification were explored on this historical case, so these
sessions are not an untouched blind test. Each individual signal nevertheless
uses only completed preceding sessions.

`reference-results.rds` holds the frozen selected-case features, votes and
previous intraday long/short paths. It is a numerical reference, not the source
of the current fit or predictions. `reference-checksums.json` protects the
input and reference files. This run does not update data or search seeds,
variables, windows or model settings.

## Signals and execution

SMA11 compares the last completed close with its eleven-session moving average.
Above means a long target for the next session; below means short. Equality
would give zero exposure, but none occurs in the 100 evaluation signals.
The rule needs initialization history and no statistical training.

The forest receives distance to SMA11, the previous intraday return, and the
previous volume divided by its trailing twenty-session average. All end at
session t-1. Distance and return are decimals; relative volume is dimensionless.
The target is Up if C(t)/O(t)-1 is strictly positive and Down otherwise, including
a flat session. The forest classifies direction without forecasting separate
opening or closing price levels.

The single fit uses 300 rows, seed 13, 500 trees, mtry 2 and nodesize 1. It
remains fixed during evaluation while completed predictor observations update
daily. A strict Up-vote majority gives Up; ties give Down. Vote fractions are
scores, not established calibrated probabilities. The actual path through tree
8 for the first evaluation session is saved and checked against that tree's
vote. The eight-observation Gini example uses hypothetical data separate from the
training sample.

Both policies fix direction before the target opening. Hold until reversal
starts in cash, opens at the first evaluation opening, keeps the same shares
after a repeated target, and closes and opens the opposite side at the next
opening after a changed target. A reversal has two charged legs. Repetition
does not buy more shares or rebalance daily. Intraday opens and closes every
active session and has no stock exposure between sessions. Both liquidate
remaining shares at the final evaluation close.

The held accounts are computed over all 100 sessions before selecting a shorter
illustration. The 24-session display therefore inherits its actual opening
position rather than resetting to cash. Its B/S letters are long/short targets;
they do not imply a new order under the maintenance policy. Green/red describes
the subsequent intraday classification and not a maintained position's total
profit. Applying the forest's intraday target to a maintained position does not
retrain it for overnight or variable-duration returns.

## Common cash and share account

Each gross and net account starts with USD 10,000. Signed shares, cash and a
separate signed dividend account determine equity. Fractional shares and fills
at the official opening/closing quotes are illustrative assumptions. Direction
uses prior information; sizing uses the assumed execution quote. This is not a
simulation of a broker guaranteeing an exact opening fill, margin or borrow
availability.

The one base-cost case has 5 basis points per actual traded notional and one
basis point per short trading session. On an entry or reversal, the net account
first closes any old position and pays its exit commission. It then reserves
any negative dividend obligation and excludes positive, nonreinvested dividend
claims from tradeable capital. With available capital A and commission rate c,
new notional is A/(1+c), so the entry fee fits within the allocation. Short
proceeds remain cash and are not spent to add another leveraged position.

A short session's charge uses the shares held during that session and its
opening quote. Additional nontrading days use the inherited short quantity,
the preceding opening quote and the intervening number of calendar days without
a session. A short covered at the Monday opening after a Friday close incurs
the intervening two extra daily units but no Monday intraday short charge.
Cash interest and cash financing rates are zero; borrowing is a separate expense.
No low/base/high cost grid is added.

Dividend entitlement belongs to the shares carried into the ex-date, including
a payment obligation for a short. The archived USD 0.25 dividend has ex-date
10 February 2025. The ledger recognizes that entitlement or obligation without
claiming a payment date or reinvesting it. Initial incoming shares are zero,
and final liquidation leaves no stock. Unsettled dividend claims remain part
of the reported ending equity.

The gross account omits commissions and borrowing charges. Gross and net follow
the same signals and sizing rule, but later capital and quantities can diverge.
Their endpoint difference is not simply a sum of dollar fees. Closing drawdown
includes initial equity; it does not measure the worst intraday excursion.

### Reconciliation with the previous intraday arithmetic

The earlier haircut charged both trading legs on starting-session exposure.
The common share account instead reserves the entry fee and charges the actual
exit notional. SMA11 — Intraday therefore changes from 23.1187415% to 23.0992317%
net; Random Forest — Intraday changes from 38.7820769% to 38.7522183%. These are
accounting changes, not changed predictions. Their signals, gross intraday
returns and classification totals are unchanged. The current maintained net
returns are 21.0261720% for SMA11 and 34.5921421% for the forest.

Buy-and-hold and the intraday always-long, always-short and hindsight-perfect
references use this same account. The hindsight reference uses the realized
future return sign and stays in cash on the flat session; it is not executable.
Buy-and-hold enters once, remains exposed overnight, receives its dividend
entitlement and exits once. It now uses actual entry/exit commissions rather
than two fees fixed to initial exposure. `account_reconciliation.csv` records
that change alongside the two intraday reconciliations.

Context for the illustrative commissions and short-sale constraints remains:

- [Interactive Brokers commissions](https://www.interactivebrokers.com/commissions)
- [Interactive Brokers short-sale costs](https://brokerage.ibkr.com/en/pricing/short-sale-cost.php)
- [SEC Regulation SHO](https://www.sec.gov/investor/pubs/regsho.htm?os=i)
- [FINRA margin accounts](https://www.finra.org/rules-guidance/key-topics/margin-accounts)

## Results, exports and historical fields

`results.rds` contains the inputs, fixed fitted forest, votes, diagnostics,
current tables and figures, plus:

- `accounts[[key]][[view]]`, for keys `SMA11_hold`, `SMA11_intraday`,
  `Forest_hold`, `Forest_intraday` and views `gross`/`net`. Each holds `daily`,
  `orders`, `lots`, `marks` and `E0`.
- `daily`: incoming shares, shares after opening orders, end shares, cash,
  dividend account, equity, return, overnight/intraday price contributions,
  commissions and borrowing fees. `Shares` and `End_shares` differ when a
  position is liquidated at the close.
- `orders`: actual entries/exits and amounts; `lots`: positions with their
  durations; `marks`: marked equity and stock exposure at observed phases.
- `paths`: four normalized current main paths with the same keys. Its `position`
  column is the target direction, while `shares` records the quantity during
  the session. Gross/net returns and wealth come from the corresponding accounts.
- `reference_accounts`: full current benchmark accounts. `buyhold_path` is the
  normalized current buy-and-hold path. `account_data`, `account_settings` and
  `signals_list` retain the common inputs and two signal sequences.

For each configuration and account view, the run exports CSVs named, for example,
`SMA11_hold-net-daily.csv`, `SMA11_hold-net-orders.csv`, `SMA11_hold-net-lots.csv`
and `SMA11_hold-net-marks.csv`. It also exports `daily-SMA11_hold.csv` and the
other normalized main paths, current table CSVs, `features-and-target.csv` and
`votes-test.csv`. Each current figure is written as PNG and PDF.

Historical haircut and long/cash calculations remain under `legacy_paths`,
`legacy_tables`, `legacy_buyhold_path` and `legacy_plots` in `results.rds`.
`historical-haircut-results.rds` separately saves the former paths, tables and
buy-and-hold path. The retained `reference_paths` field is also the earlier
haircut benchmark calculation; use `reference_accounts` for current comparisons.
Those historical objects are not additional current policies. The result map
lists current table/figure outputs and their actual source blocks.

`checks.json` records run checks; `session-info.txt` records the runtime actually
used. The run compares 1,200 selected feature values, 200 vote counts, previous
intraday paths and known confusion/AUC totals with the frozen reference before
constructing the new accounts. Prefix checks reconstruct all 400 feature rows
from earlier observations. The account helper validates ordered inputs and
reconciles changes in equity with price contributions, dividends and expenses.
The current accounts preserve 62 correct SMA11 intraday directions and 63 forest
directions. These checks reproduce the selected case, not general profitability
or all results of the book.

## Diagnostics and figures

The confusion matrices and ROC assess the two signal generators against one
intraday target; they are not repeated for each execution policy. Actual Up/Down
are rows and predicted Down/Up are columns. Evaluation has 58 Up, 41 strictly
falling and one flat session, with the latter two jointly Down. ROC uses Up
votes divided by 500, gives half credit to tied Up/Down scores, and shows the
fixed SMA11 rule as one operating point. No threshold is optimized. Accuracy
and AUC do not measure trading profit.

Additional current exports cover gross/net returns, execution counts, position
duration, overnight exposure, additive dollar attribution, declared subperiods,
selected dated episodes, closing drawdowns and recoveries, and retrospective
neutralization of positive log-growth contributions. The neutralization is a
descriptive accounting sensitivity, not a rerun with optimized trading exclusions.

The first price and return graphics describe the 100-session trading calendar;
the training/evaluation history is introduced with the forest. The shared
illustration covers 24 execution dates, 27 January through 28 February 2025,
with information dates below and execution dates above. The forest figure shows
all Up-vote fractions and the strict 50% boundary. Its colors classify realized
intraday direction, not calibrated probabilities or net profit.

Wealth figures use a single taller panel. Colors consistently identify the four
configurations: blue (#165A96) for SMA11 — Hold until reversal, orange (#D55E00)
for SMA11 — Intraday, purple (#8E3B91) for Random Forest — Hold until reversal,
and near-black (#222222) for Random Forest — Intraday. Buy-and-hold is gray
(#888888). Net is opaque and gross uses the same color with transparency;
opacity never changes the identity of an execution policy. The final four-way
comparison is net only. The complete numerical values remain in the RDS/CSV
outputs; the book applies presentation rounding.

The current book presents the first four consecutive operations as event lists
rather than dense ten-row display tables. Complete 24-session operation records
and the full 100-session ledgers remain in the CSV outputs. The held-forest
figure plots the same vote fractions as Intraday, with maintenance and reversal
identified using the actual incoming position. All current wealth plots mark
each final observation with a small circle using its curve's color and opacity.
Signed targets are displayed as +1/-1 in the vote example; raw numeric targets
and all financial calculations are unchanged.

## Completed positions and signal-window figures

`presentation-helpers.R` computes returns of the existing completed lots and
constructs held-signal and actual-tree displays. `position-diagnostics.R` adds
the summaries, the two 24-session held-signal figures, the eight-case Gini
figure and the compact route through fitted tree8. It changes no signal,
execution, account, training row or vote. A colored held-entry letter refers
to the complete gross lot, including nights and dividends, not its first
intraday direction. The input and execution dates remain distinct.

The four `*-completed-positions.csv` files retain allocations, P&L and returns.
Net return divides a lot's P&L by entry notional plus entry commission; short
returns use this allocation convention rather than a broker margin amount.
The average is calculated after computing each return. The last held lot is
closed at the final observed close. Per-side gain/loss counts are net and are
not directional-accuracy counts. Full activity, calendar-night and historical
accounting tables remain exported even when no longer printed separately.
