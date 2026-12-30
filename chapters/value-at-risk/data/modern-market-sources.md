# International market marks, 2017–2026

The original review used files retrieved on 7 December 2026. The five
files included here were retrieved on 29 December 2026 from the same
sources. The raw files have different byte fingerprints. Rebuilding the
two cases with the published date limits reproduced both reference
objects exactly in R 4.6.2, including coverage, forecasts and trade
examples. The earlier hashes are recorded below for provenance. The FRED
comparison was a separate review check and is not an input to either run.

| Input | Source at retrieval | SHA-256 of reviewed file |
|---|---|---|
| dow.json | [Yahoo Finance DJIA daily chart data](https://query1.finance.yahoo.com/v8/finance/chart/%5EDJI?period1=1483228800&period2=1796083200&interval=1d) | `beecaffa34d74270aed42744b8c9863e8abe238dbd1150420e2f22939ed97730` |
| ftse.json | [Yahoo Finance FTSE 100 daily chart data](https://query1.finance.yahoo.com/v8/finance/chart/%5EFTSE?period1=1483228800&period2=1796083200&interval=1d) | `fecc7a55d3c81bfb61c379dcb97b855170beb3579b0bc64f07c12f8ade66ced0` |
| cac.json | [Yahoo Finance CAC 40 daily chart data](https://query1.finance.yahoo.com/v8/finance/chart/%5EFCHI?period1=1483228800&period2=1796083200&interval=1d) | `a6871f0b05f7c8c8784ad534e90bf53f8c31d8754035996902065f81ad3423a8` |
| nikkei.json | [Yahoo Finance Nikkei 225 daily chart data](https://query1.finance.yahoo.com/v8/finance/chart/%5EN225?period1=1483228800&period2=1796083200&interval=1d) | `6e63ca4db5856091522bed039439f84db92d8df7b74117e22ef8f9500224fa77` |
| ecb.zip | [ECB euro reference rate archive](https://www.ecb.europa.eu/stats/eurofxref/eurofxref-hist.zip), file `eurofxref-hist.csv` inside | `3aa3bb39efadd76fd014ccbd71428436f24eb4c3dc92f6b0eb15613299e65675` |
| fred.csv, cross-check only | [FRED DJIA and Nikkei 225](https://fred.stlouisfed.org/graph/fredgraph.csv?id=DJIA,NIKKEI225&cosd=2017-01-01&coed=2026-11-30) | `203b9e6c6adee2fa4e1dcabdab7d4bb20bd80c0e7a3c4a266b4d2d1064d53ffe` |

The importer applies absolute local dates from 1 January 2017 to 30 November 2026 inclusive using the timezone embedded in each Yahoo response. It reads the unadjusted index close, not a fund price or a distribution-adjusted return. It uses the ECB USD, GBP and JPY reference marks per EUR as explained in its [daily publication notes](https://www.ecb.europa.eu/stats/policy_and_exchange_rates/euro_reference_exchange_rates/html/index.en.html). Reference rates are usually updated around 16:00 Central European time and are indicative. Use local close dates for all four index markets. The calendar uses their intersection and the common FX data, with no carry-forward of a closed market. To classify a return interval as one trading session, the two joint close dates must occupy consecutive rows in each of the seven separately validated series. A missing vendor close can produce the same exclusion as an unmatched holiday. For example, the FTSE close on 22 December 2020 is null in the source. The return from 21 to 23 December is omitted from the one-session risk sample. The trading wealth calculations retain the common-close intervals excluded by this screen so the observed price changes still accrue to investors. A reader who rebuilds with a later ECB file should expect the archive's byte-level fingerprint to change because later marks are present. Rows beyond the cutoff are never used.

The index restrictions include the rights notice at [FRED DJIA](https://fred.stlouisfed.org/series/DJIA) and the data-use terms at [Yahoo Finance](https://legal.yahoo.com/us/en/yahoo/terms/otos/index.html). Use source access consistent with provider terms.

### Original review file fingerprints

- `cac.json`  `c50ecdc3487b70e2250cc7ea11a9d358f49bb1a14cf282f45a258a57da6b2b05`
- `dow.json`  `30c5da0b72c9d3afa04b18a9afb40939dd7e4b6438f214bf0d09ed4dd3dce3b2`
- `ecb.zip`  `171838853de5975c1b837195b908b75569617f3a34e4af266ec0b9201b3fae47`
- `ftse.json`  `639ae19cc106b65a860f7b7b5fe76d8c1fae77d98ae07b2d49786c0cbc7daf5b`
- `nikkei.json`  `b73eff620951583478e4b980f04eb7ebe05888c4e3a879556b7a2060af733616`
