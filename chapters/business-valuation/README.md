# 17. Business Valuation and Acquisition Decisions

Use `open_chapter(17)` for an editable copy. Use `start_chapter(17)` for the reference report in `output/business-valuation/chapter.html`.

The reference decision is March 4, 2026, at the New York equity close.
From the extracted companion package's root, run:

    Rscript chapters/business-valuation/run.R

The default is `output/business-valuation/`. An optional first argument
sets another directory outside frozen inputs. The financial calculations use
base R. The cash-flow figure uses ggplot2 and the shared presentation helper
in `support/figure-theme.R`. The other four figures use base graphics. The
runner writes CSVs and an RDS with full-precision values, and creates five
figures, including the pilot decision tree in pilot.pdf and the bridge
from operating value to a price per share in equity_bridge.pdf.
The imperfect-pilot comparison uses the same state payoffs and timing.
`option_signals.csv` reports joint probabilities and actions by signal,
and `option_signal_value.csv` reports the value and maximum fee.
It uses no random draws and makes no network requests.

The observed inputs are the O'Reilly financial and disclosure tables, the
three dated closing quotes, filings and guidance available by the cutoff,
and the documented rate and published estimates. Money is in USD millions
unless stated. Peer rows preserve the original currency and date of each
denominator, and the two transaction records state different consideration
bases. Forecasts, modeled borrowing spreads, the terms of the hypothetical
buyer and the pilot are explicitly assumed. The underlying records and ways
to verify them are listed in [ORLY-SOURCES.md](data/ORLY-SOURCES.md),
[peers-sources.md](peers-sources.md), and [market-sources.md](market-sources.md).

## Try a change without editing the data

Start R in the project folder. Load the functions and inputs once.

~~~r
source("chapters/business-valuation/setup.R")
source(file.path(bv_module_dir, "analysis.R"))
source(file.path(bv_module_dir, "figures.R"))
~~~

Table 17.7 selects inputs from `data/scenarios.csv` and reports four
ratios in percent in `scenario_inputs.csv`. Table 17.8 reports the
**outputs** in `scenarios.csv`. To change the mature central margin,
set `bv_scenarios$Central$margin_mature <- 0.20` and run this block.

~~~r
bv_scenario_inputs <- valuation_scenario_inputs(bv_scenarios)
bv_scenario_values <- lapply(bv_scenarios, function(row) {
  valuation_dcf(bv, row)
})
bv_value_table <- valuation_scenario_table(bv_scenario_values)
bv_base <- bv_scenarios$Central
bv_value <- bv_scenario_values$Central
bv_path <- bv_value$path
bv_scenario_inputs
bv_value_table
valuation_cash_flow_plot(bv_value$path)
bv_sensitivity <- valuation_grid(bv, bv_base)
valuation_sensitivity_plot(bv_sensitivity)
~~~

Only the central row should move, from USD 67.75 to USD 69.38 per
share. Restore the margin to 0.195 and rerun the block. To test just
the cash needed at closing, keep the stand-alone forecast fixed and
change `replacement` from the disclosed supplier amount to zero.
Rerun from `buyer <-` through the plot, without sourcing the inputs again.

~~~r
replacement <- bv$note[["supplier_finance"]]
buyer <- valuation_acquisition(bv_value$equity, bv$shares_m, bv$price,
  bv_base$tax, replacement)
buyer$base$offer_per_share
buyer$bids
bv_value_lenses <- valuation_lenses(bv_value_table, bv_peer_bridge, buyer)
valuation_lenses_plot(bv_value_lenses)
~~~

The conditional offer moves from USD 68.54 to USD 68.91. In
`acquisition.csv` the unrounded split is `offer_per_share` and the
whole-cent ceiling is `highest_cent`. Compare that ceiling with the
next cent in `bids.csv`. Its `offer` column gives the nearest cent to
the split above stand-alone value within the ceiling. A missing offer
means that no premium can be quoted on those terms. The chart in
`values.pdf` uses the quoted offer when available. `supplier_forecast.csv`
belongs to the separate debt-like treatment. In `rate_check.csv` the
semiannual conversion changes only the rate convention. `pilot_fees.csv`
compares the largest acceptable fee with the next USD 10,000 step.
Interactive work changes in-memory results only. The chapter runner
always recreates the archived case in its output directory.

For research that re-extracts the reference ORLY filing, set SEC_USER_AGENT
to an organization name followed by a valid contact email. Then run
Rscript chapters/business-valuation/download-data.R with an optional new
output directory. That path uses curl, digest, jsonlite and xml2. It
appropriately identifies requests, uses the original accession, reconciles
the SEC API facts with the inline filing, and verifies the frozen tables.
The numerical analysis also runs offline without these packages. Quote
verification is by the identified daily rows or another licensed provider.
The existing frozen tables should only change under a new research decision.
