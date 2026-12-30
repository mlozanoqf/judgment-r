# Treasury spot prices for the coupon-date bond

`treasury-zero-2025-12-31.csv` selects the December 31, 2025 row and nine
numeric fields of the Federal Reserve Board's staff nominal yield curve
[download](https://www.federalreserve.gov/data/yield-curve-tables/feds200628.csv)
retrieved December 7, 2026. The full source download's SHA-256 was
`87e048ddcd2633558a3c8c0e20f6d9559f2c88299cc40ffe9d31a1c7b59c13b2`.
The runner uses the published `SVENY01`, `SVENY02` and `SVENY03`
continuously compounded **percent** zero-coupon yields at whole-year
maturities. The six `BETA` and `TAU` parameters from the same row
can independently reproduce those yields up to the publisher's rounding.
The `SVENPY` par yields use a different convention and are outside
this calculation.

The [methodology and publication notes](https://www.federalreserve.gov/data/nominal-yield-curve.htm)
describe a fitted curve from off-the-run nominal Treasury coupon securities,
excluding bills, floating-rate notes, on-the-run and first-off-the-run
securities. The source is typically posted weekly and can be revised.
The archive dates the fitted curve to the valuation date and records a
later download. It supplies a retrospective benchmark, with no claim that
this Fed file or price could have been obtained by a trader on December 31.
The bond, \$97.50 price, \$0.40 fee and scheduled year-end payments are
the chapter's separate hypothetical inputs. No business-day adjustments
are applied to those anniversary dates.
