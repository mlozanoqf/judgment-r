# 14. Financial Management: Investment, Incentives, and Control

Use `open_chapter(14)` for an editable copy. Use `start_chapter(14)` for the reference report in `output/financial-management/chapter.html`.

Run from the project folder with R 4.1 or newer:

```sh
Rscript chapters/financial-management/run.R
```

Pass a directory argument to write the outputs there. The default
destination is `output/financial-management/`. The runner uses
only base R and ships no external data inputs.

To run the listings in the book interactively, open R at the same root.
Begin with the three lines in the store example.

```r
source("chapters/financial-management/analysis.R")
source("chapters/financial-management/figures.R")
fm <- financial_management_results()
```

The order budget, the store decision and the financing examples answer
different questions. Only the second uses Alder. Within each illustration
the cash amounts are comparable US dollars. The order budget excludes a
later customer collection. The O’Reilly covenant inputs are in thousands
of US dollars from its September 2026 Form 10-Q, pages 20–21. The
additional rent is an illustration.

The runner writes CSV tables, `results.rds` and four vector drawings.
`order_blocks.pdf` separates new business from transfers.
`claim_payoffs.pdf` divides assets at maturity.
`underinvestment.pdf` follows the cost and receipt of completing a job
under existing debt. `renegotiation_tree.pdf` shows what happens if
the lender can help pay the contractor.

The names below are components of `fm` and the file names before `.csv`.

- `friday` varies the payout, holding payroll, materials and the credit limit
  fixed. Try `fm_friday(c(1, 1.01), materials = 20)` to test the cash limit.
- `operating_plans` compares two uses of a store. `break_even` and
  `diversion_sensitivity` separate operating and opening costs.
- `diversion_cases`: four, six and seven diverted blocks at 16 gross blocks.
- `margin_cases` and `margin_thresholds`: common and different store margins,
  including the common break-even margin of 50/12 dollars per block, the
  new-store threshold of 70/16 with the old margin fixed at five dollars,
  and the 4.25/5-dollar case with a two-dollar negative surplus.
- `priority` and `financing` compare two arrangements for the same assets.
  `debt_states` and `expected_payoffs` use the physical probabilities
  stipulated for the operating policies.
- `all_solvent_states` and `all_solvent_expected_payoffs`: a separate
  90/110-dollar policy that always pays the 80-dollar debt promise.
- `claim_payoff_grid`: the state payments used by
  `plot_financial_claim_payoffs(fm)`, including the kink at 80 dollars.
- `completion` gives the changes for each party after learning the state.
  `compensation` and `misclassified` track the choice of orders under
  two bonus agreements. `covenant` reconstructs the two credit tests.
  `rent_limits` converts both distances to additional rent (USD thousands).
- `renegotiation_outcomes` and `renegotiation_thresholds` give net
  settlement-date payments and the limits on the lender's contribution.
- `offer_grid`: offers of 8, 10, 15, 20 and 22 dollars, with shareholders
  accepting ties. The `*_if_invest` columns describe conditional payments.
  The `*_after_response` columns condition on that offer actually being made
  and then apply the shareholders' acceptance decision. A rejected offer is
  not paid. At 22, shareholders would accept if it were offered, but the
  creditor's 58-dollar outcome falls below its 60-dollar outside payment.
  The flag `creditor_weakly_prefers_offer` is false. The creditor would
  choose a different offer.
- `strict_offer_grid` and `offer_choices`: the stricter shareholder rule,
  with a one-cent grid. Its smallest acceptable offer is 10.01 dollars.
  This grid result does not imply a smallest strictly acceptable offer on
  a continuous range. The shareholders would accept any offer above ten
  in that range, including a slightly smaller one still above ten.
- `constrained_offer` applies the morning cash limit to the same game.
  To reproduce the change in R, add `owner_cash = 18` to the call to
  `fm_offer_response` in the book and recompute `best`. The owners can
  afford payments up to 18 dollars. The lender must contribute at least 12.
- `funding_terms` compares a contribution with a conditional debt reduction.
  `funding_range` removes the cash limit and changes the customer's payment.
  Call `fm_funding_range(c(35, 30, 25))` to see how the interval closes.

The illustrated game uses a creditor who would strictly prefer to offer
the minimum acceptable amount to waiting. Use `fm_funding_range` to examine
other terms, including ties and cases in which agreement is impossible.

To give the owners the right to propose terms, rebuild the one-cent grid
from the book using `fm` from the first listing above. Assume the owners
could pay the full bill and the creditor accepts a tie. Compare the
creditor's proceeds **if work goes ahead** with the 60 it can collect by
declining. Among the terms it would accept, which would the owners request?

```r
base <- fm$renegotiation_outcomes[c("shareholders", "creditor")]
bill <- fm$inputs$completion_cost
offers <- seq.int(0, round(100 * bill)) / 100
response <- fm_offer_response(offers, base[1, ], base[2, ], cost = bill)
acceptable <- response$creditor_if_invest >= base$creditor[1L]
owner_net <- ifelse(acceptable, response$shareholders_if_invest,
                    base$shareholders[1L])
response[which.max(owner_net), c("offer", "shareholders_if_invest",
                                "creditor_if_invest")]
```

The first column is still the creditor's contribution, now requested by
the owners. It rises to 20. The same 80 is paid to the creditor at maturity.

Run the independent base-R case checks from the same companion root:

```sh
Rscript chapters/financial-management/tests.R
```

An optional output-directory argument also checks the runner's CSV values
against the calculated objects. No packages or external data are required.
