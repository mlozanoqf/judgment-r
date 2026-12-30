# Reference S&P 500 prices

`training-prices.rds` and `evaluation-prices.rds` contain dated closing levels
downloaded directly from Yahoo Finance for `^GSPC` on 1 November 2026.
Both use the `close` field, not `adjusted`. They preserve the exact binary
values used to establish the chapter's numerical reference.

Training requested 2015-07-10 through 2020-07-10 with the provider's exclusive
end cutoff: 1,259 prices ending 2020-07-09. Evaluation uses the next 20
closes, 2020-07-10 through 2020-08-06. The first evaluation return uses the
last training close as its preceding price. Parameters are estimated with
training returns; each later daily refit uses only prior test observations.

`provenance.json` records provider requests and original response hashes.
`reference-checksums.json` identifies the input files supplied here.
The separate downloader preserves the original symbol and date conventions
and writes refreshed inputs elsewhere. Historical observations can be revised
by the provider. These prices are observed index levels, not simulated data.

`daily-evaluation-prices.csv` is the follow-on archive for §11.11 (7 December
2026 retrieval). It contains the final training close, the same 20 evaluation
closes, and each subsequent available NY trading-session close through
30 November 2026. The dated data check requires exact agreement on the 21
overlapping closes before the daily evaluation. The calculation uses these
observations alongside the original training archive. Source metadata and
parser selection are in `daily-evaluation-provenance.json`.
