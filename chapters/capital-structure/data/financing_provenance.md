# Financing observations available at 31 March 2026

Prepared for the capital-structure chapter. Monetary columns ending `_musd` are
USD millions; shares are individual outstanding shares, not millions or diluted
weighted-average shares. Rates are annual decimals. Source copies were inspected
and downloaded to a temporary working directory outside the repository.
Only factual observations, explicitly derived totals and our own labels are
redistributed here. No annual-report or prospectus text/PDF is packaged.

## Primary documents and availability

| ID | Period / dated document | SEC filing date | Direct primary source |
|---|---|---|---|
| WMT_FY2026 | Year ended 31 Jan 2026 | 13 Mar 2026 | [Walmart 10-K](https://www.sec.gov/Archives/edgar/data/104169/000010416926000055/wmt-20260131.htm) |
| HD_FY2025 | Year ended 1 Feb 2026 | 18 Mar 2026 | [Home Depot 10-K](https://www.sec.gov/Archives/edgar/data/354950/000162828026019436/hd-20260201.htm) |
| MSFT_Q2FY2026 | Quarter/six months ended 31 Dec 2025 | 28 Jan 2026 | [Microsoft 10-Q](https://www.sec.gov/Archives/edgar/data/789019/000119312526027207/msft-20251231.htm) |
| MSFT_FY2025 | Year ended 30 Jun 2025 | 30 Jul 2025 | [Microsoft 10-K](https://www.sec.gov/Archives/edgar/data/789019/000095017025100235/msft-20250630.htm) |
| HD_2035_PROSPECTUS | Prospectus dated 8 Sep 2025 | 10 Sep 2025 | [Home Depot 424B2](https://www.sec.gov/Archives/edgar/data/354950/000110465925088715/tm2525219-2_424b2.htm) |
| HD_2035_TERMSHEET | Pricing 8 Sep 2025 | 8 Sep 2025 | [Home Depot final pricing FWP](https://www.sec.gov/Archives/edgar/data/354950/000110465925088305/tm2525583d1_fwp.htm) |
| HD_2035_COMPLETION | Completed issue 15 Sep 2025 | 15 Sep 2025 | [Home Depot completion 8-K](https://www.sec.gov/Archives/edgar/data/354950/000110465925090021/tm2525940d1_8k.htm) |

The SEC filing-index pages confirm publication dates. Every document precedes
31 March 2026. Retrieval in November does not change the information cutoff.
The manifest records exact URLs, retrieval time and SHA-256 of the inspected
bytes, not a promise that the regulator will always serve identical HTML bytes.

## Balance and market-capitalization schema

`financing_balance.csv` contains the three firms, with balance/filing/share dates.
Its `price_usd` values are 31 March closing prices supplied by the beta-data
workstream: WMT 124.28, MSFT 370.17 and HD 328.89 USD. These are quote-cent values;
use the beta-data source manifest for price provenance. Market equity is derived
as price times the latest available cover-page outstanding shares, divided by
one million. It is a proxy at the decision date: share counts are dated
11 Mar (WMT), 22 Jan (MSFT) and 4 Mar (HD), not known exact 31 March counts.
Do not use EPS weighted-average or diluted shares as interchangeable counts.

The declared WACC debt proxy includes notes/borrowings and finance leases,
excludes operating leases, and uses the latest disclosed fair value when
available. Lease liabilities and other borrowing balances without a separate
fair-value disclosure remain carrying-value proxies. This is a mixed but
explicit practical proxy, not an observed market value of all debt at 31 March:

- WMT: 36,777 latest fair value of long-term debt + 6,596 short-term borrowings
  (carrying approximates fair value in the report) + 6,761 finance leases = 50,134.
- MSFT: 37,300 latest fair value of notes + 60,151 finance leases = 97,451.
- HD: 44,653 senior-note fair value + 4,464 commercial paper + 597 other debt
  + 2,963 finance leases = 52,677. The last three components use carrying proxies.

`senior_notes_fair_musd` labels the comparable fair-value input; for Walmart
this is the report's broad long-term-debt fair-value disclosure, whereas HD's
is explicitly senior notes. `other_debt_proxy_musd` is everything added to that
fair value except finance leases; it must not be added twice.

**Finance leases already appear inside HD's long-term-debt lines.** HD's
55,772 of reported debt is 4,464 + 4,967 + 46,341 and already includes 2,963 of finance
leases. `borrowings_book_musd` excludes those leases and equals 52,809. WMT and
Microsoft show finance leases separately from their borrowing lines. The
separate `financing_borrowings.csv` reconciles current/noncurrent borrowings
on that consistent basis; HD's current borrowings subtract 288 of finance leases
and noncurrent borrowings subtract 2,675.

Microsoft's note 9 distinguishes face principal 46,207, carrying value 40,262 and
estimated fair value 37,300. The carrying bridge is
46,207 − 1,117 unamortized discount/issue costs − 21 hedge adjustment − 4,807 exchange
premium = 40,262. It is incorrect to use the maturity total as carrying or market
value. Note 12 places finance leases 3,738 in other current liabilities and 56,413
in other long-term liabilities; operating leases 5,520 + 17,345 are separate.
The three `weight_`/market totals are derived, not separate observations.

## Flows, periods and liquidity

`financing_flows.csv` preserves annual WMT/HD periods and the raw Microsoft
FY2025 and comparative/current six-month amounts. The Microsoft TTM row is
explicitly derived: FY2025 + H1 FY2026 − H1 FY2025. Thus TTM CFO is 160,506 and cash
PP&E additions 83,094; operating income 142,559 and reported gross interest 2,643.
The Microsoft TTM ends 31 December, not 31 March. The most recent report available
at the cutoff remains the December report. HD's annual period has 52 weeks.

CFO minus cash PP&E additions is an illustrative internally generated-cash
measure, **not FCFF**. In particular, it omits new assets obtained without cash
under finance leases. Microsoft reports 15,477 of such finance-lease ROU additions
in the latest six months, alongside 1,340 of lease principal cash payments and
1,161 of lease interest cash flows. A WACC application that treats finance
leases as financing must use consistent FCFF/investment/lease-payment treatment;
these raw CFO figures are not a ready-made FCFF forecast.

Coverage based on operating income divided by reported gross interest is a
rough diagnostic, not a covenant or universal debt-capacity statistic.
Microsoft's interest expense includes finance-lease interest and is affected
by capitalization of debt interest. HD's 2,412 includes 113 finance-lease interest.
Walmart's income-statement financing charges are 2,318 debt plus 481 in its
finance-lease-labelled row; the narrower lease note identifies 383 as finance
lease interest alone. Preserve that distinction instead of asserting all 481
belongs to the 6,761 lease liability. Do not infer a marginal borrowing rate by
dividing these historical expenses by one closing debt balance.

`financing_additional_facts.csv` gives the component interest, liquidity and
lease observations. Walmart's 15,000 undrawn US committed facilities and HD's
11,000 undrawn backup facilities are available facilities, not cash assets.
WMT and HD current liabilities include substantial operating payables; the
current ratio alone is not a debt-service assessment. HD's 4,464 short-term
commercial paper and long-term maturity schedule must be considered separately.

In WMT_FY2026, Note 5, pp. 66–67, the 15,000 of undrawn commitments
supporting U.S. commercial paper at January 31 comprises 10,000 on a
364-day facility then due to expire in April 2026 and 5,000 on a five-year
facility due to expire in April 2030. Keep that use of the facilities in
view before allowing a second draw against the same capacity. The same
note reconciles 38,802 of unsecured debt to the 38,166 total reported
below. The net adjustment of −636 includes discounts, deferred borrowing
costs and hedging adjustments. For a dated payment instruction use the
individual note terms. Amounts in this paragraph are USD millions.

## Maturity and lease-payment files

`financing_maturities.csv` preserves reported fiscal-year labels and scope.
Walmart labels its first bucket 2027; HD labels its approximately corresponding
next fiscal bucket 2026. These are corporate fiscal calendars, not identical
calendar-year labels. Compare ordinal buckets with the native labels disclosed,
or show separate company panels. WMT's reported long-term-debt maturities sum
to 38,166 and exclude short-term borrowings and the separate lease schedule.
HD's 49,397 is explicitly principal excluding finance leases; CP is outside it.
MSFT's 46,207 is note face principal, with the remaining six months of FY2026
separate from whole FY2027. Do not relabel FY2027 as “next 12 months”.

`financing_lease_payments.csv` contains undiscounted contractual payments,
including imputed interest. These are not liability carrying values and must
not be added to debt. Discounted liabilities reconcile to the balance file.

## Bond case and analytical sensitivity

The HD 2035 tranche is a real USD 1 billion issue, priced 8 September 2025, settled 15 September 2025,
with a 4.650% coupon, 99.691 public price per 100 and a 4.689% quoted reoffer yield.
The 0.450 per 100 underwriting discount leaves 99.241 before other issue expenses.
The full three-tranche offering estimates USD 2.9 million other expenses, with no allocation
to this tranche supplied; do not claim 99.241 is after every issuance expense.
Coupons are semiannual, on 15 March and 15 September, first payable 15 March 2026, on a 30/360 basis. The note is callable:
make-whole before 15 June 2035 and par-call thereafter. A simple 20-coupon IRR is a
promised maturity-cash-flow illustration, not an option-adjusted spread.

HD_FY2025 reports using about USD 2 billion from the September 2025
offering to repay commercial paper associated with the GMS acquisition.
Only USD 1 billion of the offering belongs to the 2035 tranche modeled
here. HD_2035_PROSPECTUS, p. S-7, specifies the business-day adjustment.
March 15, 2026 is a Sunday and September 15, 2035 a Saturday. Payment moves
to the next New York banking day without extra interest. The quoted-yield
calculation uses the twenty scheduled half-years. A treasury calendar
must use the dates on which payments actually clear.

This **2025 issuance yield is not an observed 31 March 2026 yield or MSFT borrowing
cost**. If no inspectable secondary quote is obtained, label later prices/yields
as analytical sensitivities. Do not label coupon, the 4.3% lease measurement
rate or a chosen Treasury spread as an observed marginal financing cost.

## Financial interpretation and limits

Microsoft is a defensible central beta example if the separate precision
assessment supports it, but its abundant liquid assets do not make financing
obligations disappear: notes 40,262 plus finance leases 60,151 exceed cash and
short-term investments 89,462. It is “net cash” only under a narrower note-debt
convention. WMT is useful for operating working capital, supplier liabilities
and liquidity facilities; HD for acquisitions, bridge funding and replacement
with dated term debt. These roles avoid pretending raw cross-sector ratios
identify an optimal leverage choice.

Operating rent remains in operating cash flow under the declared convention.
A tax factor applied to the aggregate debt cost is an analytical marginal-tax
assumption subject to utilization, not a claim that every financial-reporting
finance lease has identical legal tax treatment. Historical effective taxes,
contractual lease discount rates, note coupons, quoted issuance yields and
assumed future debt costs answer different questions.
