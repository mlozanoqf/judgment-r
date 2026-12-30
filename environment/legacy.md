# Earlier Linux environment for R 4.5.3

These records document the original comparison environment and the separate
graphics toolchain. For the current R 4.6.2 installation use the
[reader instructions](../README.md). The paths and commands below are
relative to the project root. Run them in a separate copy if reconstructing
the earlier libraries. The historical sample descriptions refer to the
earlier code and inputs.

## Additional software for the integrated parts

Use the base R 4.5.3 environment and the 17 pinned econometrics additions documented
below. The portfolio and Blockchain examples need 26 further packages, recorded
separately in `environment/integration-additional-packages.tsv` and
`integration-additional-sources.tsv`, with exact source URLs and SHA-256 hashes.
The base 193 package versions remain unchanged. These records describe the
tested Linux x86_64 environment; other platforms have not been tested here.

GLPK/GMP and COIN/SYMPHONY are required for the portfolio backends. From this
package root, after activating the base environment, prepare a separate prefix:

```sh
export JUDGMENT_SYSTEM_PREFIX="$PWD/.integration-system"
export JUDGMENT_R_LIBRARY="$PWD/.integration-r-library"
mkdir -p "$JUDGMENT_SYSTEM_PREFIX/conda-meta" "$JUDGMENT_R_LIBRARY"
touch "$JUDGMENT_SYSTEM_PREFIX/conda-meta/history"
micromamba install --yes --prefix "$JUDGMENT_SYSTEM_PREFIX" --file environment/integration-system-linux-64.lock
Rscript --vanilla environment/install-integration-system.R "$JUDGMENT_SYSTEM_PREFIX"
export LD_LIBRARY_PATH="$JUDGMENT_SYSTEM_PREFIX/usr/lib/x86_64-linux-gnu:$JUDGMENT_SYSTEM_PREFIX/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export CPATH="$JUDGMENT_SYSTEM_PREFIX/usr/include:$JUDGMENT_SYSTEM_PREFIX/include${CPATH:+:$CPATH}"
export LIBRARY_PATH="$LD_LIBRARY_PATH"
export R_LIBS_USER="$JUDGMENT_R_LIBRARY${R_LIBS_USER:+:$R_LIBS_USER}"
Rscript --vanilla environment/install-integration-additions.R "$JUDGMENT_R_LIBRARY"
```

A C/C++/Fortran toolchain and `dpkg-deb` are needed for this recorded Linux
installation. The source installer verifies each archive and installs in
dependency order; Rsymphony uses the supplied COIN headers/libraries rather
than its incompatible pkg-config probe. Keep the environment exports active
when running the chapters. Preserve your proxy and CA configuration for
installation; do not disable certificate validation. Compilation/restoration
and a fresh R session are distinct checks: the package records identify the
runtime actually used for the numerical comparisons.

## Building and Evaluating Time Series Forecasts

Download `judgment-r.zip` and extract the complete project folder.
Use that folder as your working directory. After creating the Linux reference
environment from `environment/conda-linux-64.lock` (commands below), run:

```sh
micromamba run -n judgment-results Rscript --vanilla environment/install-econometrics-additions.R
micromamba run -n judgment-results Rscript --vanilla chapters/time-series-forecasts/run.R
```

The additional source packages have pinned versions and SHA-256 checksums in
`environment/econometrics-additional-sources.tsv`. They add fpp3/fable and X-13 to the
base environment, and ggrepel for readable portfolio labels. Source installation requires the compilation tools supplied
by that Linux lock. See `chapters/time-series-forecasts/README.md` for its reference data, recorded
NNAR random state, result map and outputs. Run chapters in separate fresh R
sessions; none needs objects left in memory by another chapter.

## Machine learning

The machine-learning module (printed Chapter 10) uses the same installed environment and supplies its own frozen
comparison inputs. Run it independently with:

```sh
Rscript --vanilla chapters/validation-and-ensembles/run.R
```

See `chapters/validation-and-ensembles/README.md` for validation, fixed seeds, calendar
coding, unknown-target prediction and the result map. It needs no prior R
session or execution of the forecasting module.

## GARCH

The complete `judgment-r.zip` package also includes the GARCH module
(printed Chapter 11).
Open the project folder as your working directory. Do not
download `run.R` alone: it needs the chapter's other files and input data.

R is required. The tested reference is R 4.5.3 with the versions in
`environment/r-packages.tsv`. The chapter loads `dplyr`, `tidyr`, `ggplot2`,
`tibble` and `scales`; they also require their dependencies. Its optional
Yahoo downloader uses `tidyquant`. Quarto and LaTeX are not required to run
the results code.

For the recorded Linux x86_64 environment, first install micromamba using
its [official installation instructions](https://mamba.readthedocs.io/en/latest/installation/micromamba-installation.html).
Then run these commands in a terminal from the project folder:

```sh
micromamba create -n judgment-results -f environment/conda-linux-64.lock
micromamba run -n judgment-results Rscript --vanilla chapters/garch-volatility/run.R
```

The explicit lock installs R as well as its packages and system dependencies.
It is for Linux x86_64. The recorded environment and a clean-session run
were checked on that platform; other operating systems were not tested here.

If you already have the recorded R environment active, run:

```sh
Rscript --vanilla chapters/garch-volatility/run.R
```

Alternatively, in an R or RStudio console whose working directory is the
the project folder:

```r
source("chapters/garch-volatility/run.R")
```

Use a fresh session. The chapter loads its own dependencies and runs from
its reference inputs; it needs no objects from other chapters. Open
`output/garch-volatility/full_summary.csv`, `forecast_losses.csv` and the PNGs in
`output/garch-volatility/figures/` to inspect the results. `results.rds` retains
full-precision numerical objects, and `session-info.txt` records the run.
See `chapters/garch-volatility/README.md` for the complete result-to-code map.

## Follow the printed code

All paths printed in the chapter are relative to this package's root.
Start an R session there with:

```r
source("chapters/garch-volatility/setup.R")
```

`chapters/garch-volatility/analysis.R` contains the full calculation sequence. Its labeled
blocks match the methodological listings and result map. The printed book
shows the essential steps; auxiliary checks, repeated operations, object
assembly and figure formatting remain in the complete code. In particular,
`helpers.R` implements daily parameter re-estimation with the same
chronological safeguards and optimizer settings as the reference.

## Reference inputs and numerical agreement

The default inputs are frozen Yahoo S&P 500 closes used for this review:
1,259 training prices through 2020-07-09 and 20 evaluation closes through
2020-08-06. RDS preserves their binary numerical precision. The data README
documents provenance, date conventions and the distinction between closes
and adjusted prices. A default run requires no network connection.

An optional new Yahoo download can be saved in a separate directory:

```sh
Rscript --vanilla chapters/garch-volatility/download-data.R
```

This leaves the reference inputs unchanged. To analyze a new download,
explicitly set `GARCH_DATA_DIR` to its directory before running the chapter.
Keep proxy and CA settings required by your environment; never disable TLS
verification. Revised provider data, software or numerical libraries can
change estimates. The reference run, seed, initialization, likelihood dates,
parameter restrictions and forecast information dates remain documented.

Thirty-one numerical objects from this implementation were compared with
the original chapter execution in the recorded runtime, including both
estimators, variance paths, intervals, diagnostics and policy losses. See
`chapters/garch-volatility/data/reference-checksums.json` for reference input hashes and
`environment/r-packages.tsv` for the package inventory.

The chapter also applies the existing forecasts to a constructed exposure
decision. Its assumed USD 10,000 daily standard-deviation budget and the
three resulting exposure caps are exported in `results.rds` and
`exposure_decision.csv`. These are additional decision calculations; they do
not change the fitted models or the original thirty-one numerical objects.

## Time-series and cross-sectional factor models

```sh
Rscript --vanilla chapters/linear-factor-models/run.R
```

This single run reproduces the time-series and cross-sectional results for
Chapters 12 and 13. The module supplies its own official archived French/Yahoo
inputs and all regression and SDF-GMM helpers. See `chapters/linear-factor-models/README.md` for result
mapping, data-vintage and sample conventions, optional downloads, and the
separate pinned graphics environment for the 3D surface and rotation.
The package reproduces the financial econometrics results independently of the
book build.
