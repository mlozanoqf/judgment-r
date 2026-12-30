# Dated risk, guidance and share-price facts

The calculation references the close on March 4, 2026. It uses the Treasury
observation of March 3 and estimates published in January.

| Field | Value and convention | Source |
|---|---|---|
| Target's market close | USD 94.27 on March 4, post-split | [Daily closing row](https://chartexchange.com/symbol/nasdaq-orly/historical/) and [contemporaneous closing report](https://www.marketwatch.com/data-news/autozone-inc-stock-outperforms-competitors-on-strong-trading-day-4091d699-47a5ea1f3b4c) |
| Ten-year risk-free proxy | 4.06% USD nominal par yield, March 3 | [U.S. Treasury March table](https://home.treasury.gov/resource-center/data-chart-center/interest-rates/TextView?field_tdr_date_value=202603&type=daily_treasury_yield_curve) |
| Broad sector beta | 0.71 cash-corrected unlevered beta and 34 companies, January 2026 U.S. Retail (Automotive) | [Damodaran's U.S. sector table](https://pages.stern.nyu.edu/~adamodar/New_Home_Page/datafile/Betas.html) and [update dates](https://pages.stern.nyu.edu/~adamodar/New_Home_Page/data.html) |
| Implied U.S. equity premium | 4.23%, start of January estimate published January 23 | [Damodaran's January release](https://aswathdamodaran.blogspot.com/2026/01/data-update-2-for-2026-equities-get.html) |
| FY2026 outlook known at the cutoff | Sales USD 18.7–19.0 billion, operating margin 19.2–19.7%, capex USD 1.30–1.40 billion, expected effective tax 22.6% | [February 4 release, SEC Exhibit 99.1](https://www.sec.gov/Archives/edgar/data/898173/000089817326000006/orly-20260204xex99d1.htm) |

The ten-year yield is a long-term proxy. The sector beta and equity premium
are estimates from their stated vintage. The central analysis uses a
hypothetical 110 basis point debt spread over the Treasury yield. The
resulting pre-tax debt cost is 5.16%. The yield plus spread is a finance
assumption. A broker loan quote or a current term structure was not used.

The module distributes one daily target quote and two peer quotes, isolated
factual observations that can be checked with the source dates. The charting
provider's historical database and full quote feeds are outside the package.
The numeric Treasury fact is federal data. The two cited Damodaran point
estimates are attributed and his original datasets are outside the package.
The original issuer documents can be accessed at the SEC. Their financial
facts are recorded in the input CSVs with source and period information.
