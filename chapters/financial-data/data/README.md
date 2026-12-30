# Frozen market and economic inputs

The original source's six `tidyquant::tq_get` calls were executed on 2026-11-01
with the configured proxy and `User-Agent: Mozilla/5.0`. Their complete returned
R objects are stored as `tq-01.rds` through `tq-06.rds`. `provenance.json` maps
each file to its original request and SHA-256 checksum.

- tq-01: AAPL with default dates; tq-02: S&P 500 with default dates.
- tq-03: AAPL requested from 1990-01-01, preserving the original argument.
- tq-04: FRED PAYEMS requested from 1948-01-01.
- tq-05: AAPL from 2015-09-01 to the exclusive endpoint 2016-12-31.
- tq-06: AAPL from 2016-12-30 to the exclusive endpoint 2017-01-12.
- wti.rds: original FRED DCOILWTICO download and date/value conversion.
- exchange-rate.rds: author-approved FRED DEXMXUS, as described below.

The original default Yahoo query currently covers about ten years, rather than
the complete available stock history. Explicit historical requests remain in
the original examples. FANG is supplied by the pinned tidyquant version.
Historical closes/adjusted prices can change with provider revisions; use the
frozen objects to reproduce this review.

DCOILWTICO is the Cushing spot series. The manuscript also discusses the April
2020 WTI futures-delivery episode; those are related but distinct price objects.
The original fallback excerpt and its dates remain in download-recipes.R.

## Approved FX replacement

The original Oanda quantmod endpoint returned HTTP 400. The current public Oanda
endpoint also failed for the source's current 180-day interval. These failures
were documented, and the author explicitly approved using FRED DEXMXUS while
explaining the changed quote and calendar convention.

The input has 118 nonmissing observations from 2026-05-06 through 2026-10-23
within the requested 2026-05-06/2026-11-01 interval. Units are Mexican pesos per
U.S. dollar. The Federal Reserve H.10 quotation is the noon buying rate in New
York City for cable transfers, not Oanda's daily midpoint. Missing observations,
including weekends and release gaps, are not filled. Plotting uses the name
USD.MXN solely as a column identifier; its provider is explicitly FRED.

The separate author-approved correction changes the 2020 recession trough in
the analysis table to April 2020. It does not alter PAYEMS or its transformation.

## Payroll release dates

`payems-april-2020-releases.csv` transcribes the two seasonally adjusted
**Total nonfarm** cells for April 2020 in Table B-1 of the BLS Employment
Situation releases. The source is the establishment (CES) series that FRED
calls PAYEMS. The release notices specify 8:30 a.m. Eastern Daylight Time.
The source pages were retrieved on 2026-12-07 UTC.

- [USDL-20-0815, May 8, 2020](https://www.bls.gov/news.release/archives/empsit_05082020.htm),
  Table B-1 `ces_table1.r.1` and seasonally adjusted column `ces_table1.h.2.9`,
  first published level 131,045 thousand.
- [USDL-20-1140, June 5, 2020](https://www.bls.gov/news.release/archives/empsit_06052020.htm),
  Table B-1 `ces_table1.r.1` and seasonally adjusted column `ces_table1.h.2.8`,
  first revision to 130,403 thousand.

ALFRED's PAYEMS May 8 vintage query returned 131,072 thousand, which differs
from the dated BLS Table B-1 release cell. The example identifies what the
agency published in those two releases and uses the archived BLS releases
for both values. The June 5 ALFRED vintage agrees with the June BLS value.
The November 2026 FRED vintage in the recession figure remains unchanged.
