# O’Reilly Automotive source record

The decision time is March 4, 2026 at 4:00 p.m. New York time (21:00 UTC). The O’Reilly Automotive fiscal year ended December 31, 2025. EDGAR accepted the annual filing, accession 0000898173-26-000009, on February 27, 2026 at 21:04:13 UTC, after that day's close. The March 5 preliminary prospectus and free-writing prospectus for the senior-note issue came after the decision cutoff. The reference liability is the latest reported year-end balance. The 10-K cover gives the latest published common-share count as of February 23, 2026. [SEC submissions](https://data.sec.gov/submissions/CIK0000898173.json) · [Original 2025 Form 10-K](https://www.sec.gov/Archives/edgar/data/898173/000089817326000009/orly-20251231x10k.htm)

## Input tables

- `orly_history.csv` reports consolidated U.S. GAAP income and cash flows for 2023–2025 and the audited balance-sheet columns for 2024–2025. The filing also has 2023 selected balance figures elsewhere. The blank balance cells keep the audited balance-sheet comparison on a uniform basis. Sales, expenses, capital spending and balance-sheet figures use USD millions. Expenses and purchases of property and equipment are positive magnitudes that the calculation subtracts. The accounts-payable field `trade_ap` includes the supplier finance obligations already embedded in the reported balance. The zero in `debt_current` reflects the filing's classification. Note 9 assigns USD 1,940 million of principal to 2026 scheduled maturities, including USD 690 million of commercial paper, even though the funded amounts reconcile to the noncurrent carrying balance. [Form 10-K, Item 8 and Note 9](https://www.sec.gov/Archives/edgar/data/898173/000089817326000009/orly-20251231x10k.htm)
- `notes.csv` includes dimensional and narrative facts that the consolidated API can omit. Its locations use the printed page numbers of the annual report. Historical and forecast lease spending are treated consistently with the operating expense convention: `op_rent` is the fixed operating lease-cost component, while `net_lease_cost` includes short-term and variable lease cost net of sublease income. The filing presents operating leases without a separately identified finance lease balance. The 2025 supplier finance program totals USD 5,145.378 million within accounts payable of USD 7,103.684 million. The terms require O’Reilly to pay the face amount of confirmed vendor invoices on their original maturities. A financing reclassification must also reconcile working capital and the claims deducted from operations value. [Form 10-K, Notes 6 and 8](https://www.sec.gov/Archives/edgar/data/898173/000089817326000009/orly-20251231x10k.htm)
- `orly_xbrl_map.csv` gives the taxonomy and tag, unscaled value, measurement unit, exact dates, accession, filing acceptance timestamp and a link to an inline filing fact. The workflow filters the accepted accession and verifies the underlying figures against the original inline document. It checks income statements, cash flow movements and opening/closing balances for all three years. Entity-wide tags and the balance-sheet date prevent inadvertent use of subgroup items or later filings. [SEC companyfacts](https://data.sec.gov/api/xbrl/companyfacts/CIK0000898173.json) · [SEC XBRL descriptions](https://www.sec.gov/search-filings/edgar-application-programming-interfaces)

## Comparability and limits

The June 10, 2025 15-for-1 stock split is already reflected in all comparative share and EPS rows in the 2025 10-K. The valuation uses 838,487,034 common shares on February 23, 2026 as the observable denominator. The FY2025 year-end count was 841,909,238 and the FY2025 diluted weighted average was 855,919,000. The diluted EPS denominator measures dilution during the fiscal year. The decision-date denominator uses the latest reported count as its proxy. The company bought roughly 4.7 million additional shares for USD 436.3 million between December 31 and February 27. Cash and debt are from the last audited balance sheet, and those buybacks make a difference to an updated bridge. Their actual funding and intervening operating cash flows are unavailable at the decision cutoff. [Form 10-K, cover, Consolidated Statements of Income and Notes 1 and 11](https://www.sec.gov/Archives/edgar/data/898173/000089817326000009/orly-20251231x10k.htm)

The 2024 acquisition of Groupe Del Vasto added 23 Canadian stores and reporting includes their earnings from the acquisition onward. The revenue growth from the 2023 base includes that change in perimeter. The U.S. comparable-store metric uses a narrower business perimeter, excludes specified channels and excluded Leap Day in 2024. In FY2025 the company opened 207 net new stores, ended with 6,585 stores, and reported 4.7% growth in U.S. comparable-store sales. [Form 10-K, Item 7](https://www.sec.gov/Archives/edgar/data/898173/000089817326000009/orly-20251231x10k.htm)

The inventory replacement-cost disclosure of about USD 6,250 million differs from the USD 5,731.385 million LIFO carrying amount. Replacement cost and proceeds from a sale depend on different transactions. The nominal debt principal from Note 9 is USD 6,040 million. The Note 3 December fair value of senior notes is USD 5,308.675 million. Adding the residual carrying value of commercial paper, used here as its fair-value proxy, produces USD 5,997.992 million. These are date-specific balance and refinancing benchmarks. [Form 10-K, Notes 1, 3 and 9](https://www.sec.gov/Archives/edgar/data/898173/000089817326000009/orly-20251231x10k.htm)

Management attributed much of the FY2025 operating cash flow decline to the timing of payments for federal renewable energy tax credits. It separately reports non-GAAP free cash flow. That reconciliation adjusts operating cash flow less capital expenditures for excess stock-compensation tax benefits and tax-credit equity investments. The chapter's unlevered cash flow begins with after-tax operating income. The separate FY2026 tax-credit commitment disclosed on February 27 had associated expected tax benefits and contingent timing. [Form 10-K, Item 7 and Notes 15 and 17](https://www.sec.gov/Archives/edgar/data/898173/000089817326000009/orly-20251231x10k.htm)

## Retrieval and rights

The three source objects were downloaded November 18, 2026 at 00:35 UTC, November 17 in Mexico City. The full submissions and companyfacts objects are updated as EDGAR disseminates new filings. Their full-file hashes record retrieval provenance. Selecting by accession and exact report dates is the reproducibility check when those API objects change.

| Object | SHA-256 of retrieved bytes |
|---|---|
| Submissions | `014448c9d129511261a31b84ead30903315f0671df9e51bc7ee34909e4350f41` |
| Consolidated companyfacts | `d8455ae8b64585f733c464df366495c4dd2a4ba99e323437a357fe1ce2e1e69e` |
| 2025 Form 10-K | `2911a537b9520beaebb4c7ce1038ef6f846afc6110e092e1d70785641193a3c7` |

The SEC describes public SEC.gov information as eligible to copy and distribute without SEC permission and requests appropriate citation. The companion distributes a narrow tabulation of reported facts, derived calculations and source links. It leaves issuer prose, graphics and complete raw files at the original source. SEC terms on agency information supply no license from an independent market-data provider. [SEC website dissemination policy](https://www.sec.gov/about/privacy-information) · [SEC programmatic access guidance](https://www.sec.gov/about/webmaster-frequently-asked-questions#developers) · [SEC Developer Resources](https://www.sec.gov/about/developer-resources)

For an optional verification of these inputs, run the command from the project folder. Set the environment variable with your organization name and your working email address. The default output is a new folder under the chapter's `refreshed` path. You can pass an empty output directory as an argument. The program writes the extracted CSVs, comparison results and source hashes. It keeps the raw downloads in a temporary directory during extraction. Package requirements for this optional command are `curl`, `digest`, `jsonlite` and `xml2`.

```sh
Rscript --vanilla chapters/business-valuation/download-data.R
```

To reproduce the extraction from locally obtained originals, the first argument names the directory containing `submissions.json`, `facts.json` and `orly-2025.htm`. The second argument selects a separate destination for the CSVs.

```sh
Rscript --vanilla chapters/business-valuation/extract-orly.R PATH_TO_ORIGINALS PATH_FOR_EXTRACTED_CSVS
```
