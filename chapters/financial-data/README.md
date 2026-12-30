# 1. Financial Data

Use `open_chapter(1)` for an editable copy. Use `start_chapter(1)` for the reference report in `output/financial-data/chapter.html`.

From the project folder, use a fresh R session:

```sh
Rscript chapters/financial-data/run.R
```

Use the reference environment described in the root README. This chapter uses
its own frozen primary-provider inputs and has no dependency on the manuscript,
other chapters or an earlier session. No network is needed by default.

The run exports 20 full-precision objects in `results.rds`, CSVs for the principal
data frames, the full monthly FANG aggregation, the Apple indicator values,
ten ggplot PNGs and the six original base-R chart outputs in `base-r-charts.pdf`.
That last file is a collection of scientific figures, not the book PDF.
The optional first argument selects another output directory.

`indicators.R` adds RSI14 using TTR's default Wilder smoothing and OBV starting
at zero on 2015-09-01. Both use the same archived Apple observations as the
existing price, SMA and Bollinger charts. Full indicator values and the three
dated comparison rows are exported; no trading rule or forecast is fitted.

The original 15 non-FX numerical objects were compared with a separate original
source execution. Fourteen are exactly identical; the only changed original
object is the recession-date table: the final trough is corrected from
2021-04-30 to 2020-04-30, explicitly authorized by the author. PAYEMS and its
three-period percentage-change calculation are unchanged. The original source
execution is preserved separately rather than overwritten.

The additional FX object is the author-approved FRED DEXMXUS replacement for an
unavailable Oanda request. It retains the 118 nonmissing business-day observations
available for 2026-05-06/2026-11-01, ending 2026-10-23. It is MXN per USD, from
the Federal Reserve H.10 noon New York buying rate for cable transfers, rather
than Oanda's midpoint quote. There is no filling or interpolation of missing days.
See `data/README.md` for the data definitions and source limitations.

`analysis.R` preserves the source transformation and plotting sequence; complete
retrieval recipes, including the original WTI fallback and the historical Oanda
call, remain in `download-recipes.R`. The printed manuscript shows representative
steps, and all execution helpers remain available here.

## Optional fresh data

```sh
Rscript chapters/financial-data/download-data.R
```

This repeats the six original Yahoo/FRED requests, the original WTI retrieval
with its original fallback, and the approved DEXMXUS substitution. Responses go
to a new separate directory; an existing nonempty directory is refused.
Keep your proxy and CA settings; TLS verification remains enabled.

To run a deliberately new analysis with those responses, set `JUDGMENT_MARKET_DATA_DIR`
to that directory. Provider revisions, new end dates and the original WTI
fallback can change the sample and results. The frozen reference inputs are
never overwritten. Each input's SHA-256 is checked before parsing.
