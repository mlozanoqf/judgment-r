> Historical inputs only. The current Chapter 9 and 10 programs both read
> [the shared monthly sales series](../../../support/forecast-sales/README.md)
> and reserve October 2025 through September 2026 for testing.

# Monthly wholesale sales and NNAR replay state

`fred-input.rds` is the direct FRED download of S4248SM144NCEN used for the
reference run on 1 November 2026. There are 154 monthly observations from
January 2010 through October 2022. Values are USD millions, not seasonally
adjusted. The 144 observations through December 2021 are training data; the
ten observations of January--October 2022 are used for evaluation only.

`provenance.json` records the provider URL, conventions and input hashes.
FRED may revise historical values; optional downloads are kept separately.

`nnar-rng-state.rds` contains the full R random state recorded immediately
before the first reference NNAR fit. The original chapter supplied no seed.
The earlier random states cannot be recovered from the available files. The
reference run has MAPE 4.52237094118319%. The state was captured once and is
replayed with the same model specification.

Use `run.R` in a fresh session: it restores this state before fitting and
forecasting NNAR. Software changes can change random algorithms or numerical
results even with the state recorded; restore the documented environment.
