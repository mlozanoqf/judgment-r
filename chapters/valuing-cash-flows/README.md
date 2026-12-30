# 15. Valuing Cash Flows for Financial Decisions

Use `open_chapter(15)` for an editable copy. Use `start_chapter(15)` for the reference report in `output/valuing-cash-flows/chapter.html`.

From the companion root, run `Rscript chapters/valuing-cash-flows/run.R`
or pass an output directory as the first argument. The examples use base R,
hypothetical cash flows and a frozen Treasury curve, with no network access.
`analysis.R` contains the
calculations printed in the chapter. `figures.R` draws them from the same
objects. The runner exports the figures, the tables, full-precision results
and a session record.

For the printed listings, start R in the project folder and run
`source("chapters/valuing-cash-flows/setup.R")` once. Continue in page order.
After the car comparison, change `higher_payment` to 10500 and run from
the payment check through `car_interest_saved` again. Print
`car_comparison` to compare the final date and the interest. Recompute
`vf_car_pv` from the next listing to compare costs today. Then restore
11000 and repeat the calculation.
The example assumes a payment high enough to reduce the principal.

You can also change the amount of principal left for the last month. In
the listing beginning with `balloon <- 90000`, set it to 60000. Run that
listing and the following one beginning with `payment_relief`. Compare
`regular`, `tail(due, 1)`, `balloon_interest` and `balloon_reserve` with
the original results. Which cash commitment changes if the reserve earns
0.5% a month instead of 1%? Restore 90000 and run both listings again
to recover the book's example. These changes in your session leave the
archived run unchanged.

The full runner also writes `car-present-values.csv` for the two dated
repayment schedules and `cent-limits.csv`. The latter reports the unrounded
threshold, the admissible cent amount and its neighbor. A nonnegative
margin means the cash requirement is met. Margins are in dollars at the
comparison date for that decision. A saving deposit must reach the target
at year 20, while an acquisition price must fit the budget today.

Four small outputs follow the decisions in the text. `order-timing.csv`
moves part of the same invoice to delivery. `month-32.csv` compares the
three balances immediately after payment 32. `refinancing.csv` keeps four
payments and tests the switching charge at that date. `policy-values.csv`
prices the same two policies under a common pair of state prices.

For these extensions, start a fresh R session in the project folder. Loading the complete calculations here also creates the helpers
used in the hidden verification steps.

~~~r
source("chapters/valuing-cash-flows/setup.R")
source(file.path(vf_module_dir, "analysis.R"))
car_exit
rbind(refinance_comparison(charge = 483.56),
      refinance_comparison(charge = 483.57))
policy_values()
policy_values(prices = c(Good = .475, Bad = .475))
~~~

Check the sign of `net_at_switch` at each charge. The installment is
unchanged. Then check whether changing only the relative prices of
the states changes total asset value or just its division between
debt and equity. Both sets of prices give a sure dollar the same
value. These calculations in memory leave the archived files untouched.

In `policy-state-match.csv`, the second and third rows use exactly the
same two receipts. The third switches which state pays more. Read `Good`
and `Bad` as dollars in one year and `assets`, `debt` and `equity` as
values today. In the session above, compare the two pricing rules.

~~~r
state_match
policy_values(prices = c(Good = .475, Bad = .475), assets = matched_cash)
~~~

Why does the difference between $89 and $101 disappear when both state
prices are equal? Check that the debt and equity values still add to the
asset value in each row. The original two policies remain in `policy-values.csv`.

For the four quarterly installments, `payment_from_goal` divides the
single repayment in month 12 by `quarterly_accumulation`. Compare it
with `quarterly_payment`, obtained by discounting to disbursement.

`savings-schedule.csv` follows the annual deposits and interest through year 20.
`car-amortization.csv` gives all 36 months without rounding intermediate balances.
`car-amortization-cents.csv` shows a payment rounded to cents for the first 35
months and the adjusted final payment. It preserves full precision for interest
accrual. `car-amortization-shorter.csv` shows how a higher monthly payment changes
the payoff date and the final installment.

`car-amortization-balloon.csv` includes the extra principal payment in
month 36. `car-balloon-comparison.csv` compares the debt after month 35,
the entire final payment and the total interest under both contracts.
`car-balloon-reserve.csv` shows the effect of the deposit rate on the
monthly saving required. `extra-cent-limits.csv` checks the least deposit
for the reserve at the lower rate, the highest installation bid when
a retrofit is available and the minimum first distribution at 1% growth.

`quarterly-loan.csv` shows all four installments of the loan that compounds monthly
and is repaid quarterly. The results object records the payment, the rate implied
by the payments, the effective annual cost and the unrounded closing balance.
It also records the present value of the installments after the first payment
and the borrowing cost after an illustrative fee. The prepayment example compares
the payoff after the first installment with the reserve needed for the other
three payments. The machine results include the discount rate at which the base
installation price leaves zero NPV.

The results object also records the second lender's hypothetical quarterly
installment, the fee at which the two loans tie, comparisons immediately below
and above that fee in cents, and the one-year forward rate for year 2.

For the order due in 60 days, inspect `order_credit` in `results.rds`.
Its two gains use different alternatives to granting credit. For the bond
settling on June 30, `bond-between-coupons.csv` shows how much of the invoice
is accounted for by each future payment. The `between_coupons` entry of
`results.rds` includes the accrued interest, invoice and the yields obtained
using the invoice and the clean quotation, respectively.

The scenarios retain the original coupon-date bond and dated spot references.
`bond-spot-curve.png` plots those three rates. The results compare
a 50-basis-point rise at year 1 alone with that rise at year 3 alone.
The separate `bond-treasury-spot.csv` result discounts those same payments
with the dated Treasury zero-coupon curve. See the [source and units](data/README.md).
They also record the cash flows under the revised investment offer and
the repayments on the two loans with equal net proceeds.
The runner also records the payoff calibration of a one-year risky bond,
break-even fees and rate shifts, a maintenance and savings budget for the
replacement, and the continuation-value grid at the illustrative asking price.
`machine-joint-scenarios.csv` compares the operating assumptions separately
and jointly. `machine-frontier.png` plots the same four scenarios against the
break-even operating conditions at the original installation price.
`bond-payment-repricing.csv` decomposes the bond's loss of value after the
25-basis-point shift, and `continuation-reinvestment.csv` links distributable
cash to growth through the required reinvestment. The scenario CSVs and
`results.rds` use unrounded figures. The results object also includes the
financing fee comparison, the revised machine offer and the continuation
required to cover the asking price.

`machine-scale-flows.csv` and `machine-scale.csv` compare the retrofit,
replacement and the additional investment required to switch from the
first to the second. `machine-revised-quote.csv` tests the savings and
service terms separately at the negotiated installation price. The
`distribution_timing` entry of `results.rds` compares a single release
of cash with a lasting change in the distribution schedule.

To build the cash flows for the two machines, start a fresh R session in
the project folder. The first comparison is still in `machine-cash-flows.csv`.
The second uses the same production, energy and service assumptions.
`machine-operations.csv` reports annual operating amounts before any sales
of equipment. `machine-rebuild.csv` includes the two machines' disposal
proceeds after tax, the purchase and the cash tied up in spare parts.
All amounts are dollars. Costs in the operations file are positive bills.
Cash payments in the dated comparison carry a minus sign.

~~~r
source("chapters/valuing-cash-flows/setup.R")
source(file.path(vf_module_dir, "analysis.R"))
rebuilt$operations
rebuilt$energy_saved
rebuilt$flows
rebuilt$bridge
c(difference = unname(diff(rebuilt$pv)),
  discounted_changes = sum(rebuilt$flows$pv_change))
without_sale <- replacement_cash_flows(new_resale = 0)
c(with_sale = rebuilt$npv, without_sale = without_sale$npv)
~~~

The old machine sells today at its remaining tax basis if replaced.
Its end-of-year-4 sale belongs only to the decision to keep it. Vary
`new_resale` alone, in gross dollars, and compare the last rows of
`rebuilt$flows` and `without_sale$flows`. The supplier's repurchase of unused
parts is a separate agreement and survives the loss of the equipment buyer.
`machine_rebuild` and `machine_no_buyer` in `results.rds` retain both cases.

To see the effect of leaving the repurchased inventory out of the
no-buyer calculation, compare `no_buyer$npv` with `npv_omitting_parts`.
The latter deliberately drops both the initial purchase and the return
of the parts. Their dollar amounts cancel only in an undiscounted sum.
The overstatement in today's dollars is `parts_cost_today`.

If the year 1 invoice for the new machine comes in at $36,000 instead of
$35,000, what changes in the tax payment and the cash available to the
firm? Leave the other three years alone. The bill rises by $1,000. With
the deduction usable in year 1, tax falls by $250. The firm loses $750 on
that date, worth $750 / 1.10 today.

~~~r
bill_change <- replacement_cash_flows(new_bills = c(36000, 32000, 30000, 28000))
bill_change$energy_saved
bill_change$flows$change - rebuilt$flows$change
bill_change$npv - rebuilt$npv
~~~

The three timing diagrams use the same inputs as the calculations. `saving-dates.pdf` aligns the deposits, `car-balance.pdf` draws the contractual schedule, and `continuation-timeline.pdf` shows the terminal value at the forecast horizon and its value today.

## Change the maintenance quote in the opening guide

After `start_chapter(15)`, open a fresh session at the project root.
Read the full-precision flows saved by that run. The year 1 operating
bills give the saving before discounting. The installation bill falls in
year 0 and stays fixed when the annual service charge changes.

```r
case <- readRDS("output/valuing-cash-flows/results.rds")
bills <- case$machine
with(bills[2, ], replace - keep)
base_charge <- case$machine_decision$maintenance[1]
at_charge <- function(annual_charge) {
  cash <- bills$incremental
  years <- bills$year
  cash[years > 0] <- cash[years > 0] - (annual_charge - base_charge)
  sum(cash / (1 + case$project_rate)^years)
}
at_charge(base_charge)
at_charge(4000)
at_charge(case$maintenance_limit)
```

The first year saves USD 24,000 under the original agreement. The
replacement's NPV falls from about USD 7,093.78 to −USD 2,415.82 at the
higher annual charge, so the original installation price would no longer
be justified. At the maintenance limit the NPV is zero within numerical
precision. Try a quote on each side of that limit and explain the choice.

This calculation leaves the reference analysis intact. If you edit that
analysis instead, reconsider its trial rates for the IRR. A search between
10% and 20% assumes that the NPV changes sign in that interval. With the
USD 4,000 quote it is already negative at 10%, so the original interval
can no longer bracket the rate.
