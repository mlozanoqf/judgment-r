# Chapters 12 and 13 reference data

The default calculation reads archived responses from the Kenneth French Data
Library and Yahoo Finance. It does not substitute a third-party dataset.

`provider-inputs.json` locates four raw official French ZIP archives and the
original manifest under `asset-pricing/crsp-202607/downloaded-2026-09-10/`, plus
the FCNTX adjusted-price CSV and manifest under
`asset-pricing/fcntx/downloaded-2026-09-10/`.

The French archives contain the original CSV bytes. `helpers.R` verifies both
the ZIP and extracted CSV MD5 against the original manifest and checks the
provider's declared CRSP version before parsing. `setup.R` verifies the Yahoo
CSV MD5. `provenance.json` supplies SHA-256 records for the packaged inputs.
The manifests retain the original retrieval timestamps rather than pretending
that frozen data were downloaded during the current run.

French source values are in percent and are divided by 100 once during monthly
parsing. Daily adjusted FCNTX prices are converted with the original
`quantmod::periodReturn` path through `tidyquant`. The CSV has 10,339 daily rows,
1980-01-02 through 2020-12-30; the requested `to = 2020-12-31` is exclusive.
The archive's first and final fund months are partial. The analysis excludes
January 1980 and December 2020 before joining the fund to full-month factor
records, leaving 490 complete months from February 1980 to November 2020.
The CSV, its original retrieval timestamp and its checksums are unchanged.

Default FF3/momentum and FF5 regression windows are 1,128 and 690 months,
respectively, ending December 2020. Raw portfolio descriptive records begin in
July 1926; the legacy corner-portfolio cumulative figure separately uses
July 1927--December 1999. These windows must not be conflated.

The optional downloader writes a fresh response to a separate directory. A
provider revision can change historical prices or returns even when the same
sample endpoint is requested. The tested live French version is 202609;
reference calculations intentionally retain 202607.

The industry transfer exercise uses the official `12_Industry_Portfolios_CSV.zip`
retrieved on December 7, 2026. `industry-manifest.csv` records the URL, CRSP
vintage, archive path and checksums. The exercise reads the first table of
monthly value-weighted returns, retains all 12 named columns including Other,
and uses July 1963 through December 2020. It verifies full coverage on those
months and compares the industries with all 25 size–value portfolios using
the same frozen 202607 factor and risk-free series. The 202609 industry file
is a separate data vintage and never alters the original 202607 inputs.
An archived 202607 industry file was not linked by the French Data Library.
