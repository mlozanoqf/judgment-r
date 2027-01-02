# 12. Time-Series Evidence on Linear Factor Models / 13. Cross-Sectional Tests of Linear Factor Models

Use `open_chapter(12)` or `open_chapter(13)` for an editable copy. Use `start_chapter(12)` or `start_chapter(13)` for the reference report in `output/linear-factor-models/chapter.html`.

The same module reproduces Chapter 12, *Time-Series Evidence on Linear
Factor Models*, and Chapter 13, *Cross-Sectional Tests of Linear Factor
Models*. The first-pass exposures and the second-pass prices use the shared
analysis and archived inputs.

From the project folder, use a fresh R session:

```sh
Rscript chapters/linear-factor-models/run.R
```

Run `restore_packages()` first, as explained in the [root README](../../README.md).
The numerical calculation uses the same R 4.6.2 reference environment as the
other chapters. The additional `ggrepel` package places labels without dropping
portfolios; its seed 13 affects placement only. No Quarto, LaTeX, manuscript,
other chapter, previous R session, or network connection is needed.

The output directory defaults to `output/linear-factor-models/`; an optional first
argument chooses another directory. Outputs include:

- `results.rds`: original full-precision objects and model audit records,
  plus the supplementary Cochrane-based comparisons described below.
- `tables.rds` and `tables/asset-01.csv` through `asset-44.csv`: all original
  numerical table payloads, before book typography. The map in
  `results-map.csv` identifies their source blocks and captions.
- CSV files for the principal data frames, including
  `portfolio_surface_data.csv`, and PNG files for 32 ordinary plots.
- `session-info.txt`: software used for the run.
- `cochrane-tables.rds` and `tables/cochrane-*.csv`: nine supplementary
  table payloads for the common-sample comparisons and numerical illustrations.

`analysis.R` contains the full labeled calculation sequence. `helpers.R`
contains parsing, performance, regression and SDF-GMM helpers. Printed
methodological listings select expressions from these same files. Display
formatting in the book does not enter the calculation package.

## Inputs and methods

See `data/README.md` for the archived primary-provider files, checksums and
monthly conventions. Frozen French inputs declare CRSP 202607; the sample
ends at 2020-12-31. FF3 and momentum use January 1927--December 2020
(1,128 months); FF5 uses July 1963--December 2020 (690 months). All use the
same 25 size-value portfolios within each window. The reader verifies
each archive and reads the first monthly block through its last dated
observation. In the 25-portfolio file, that block contains value-weighted
returns. The next monthly block reports equally weighted returns for the
same dates. Appending it would mix two investment rules.

FCNTX monthly returns use the frozen Yahoo adjusted prices. The effective
fund/factor comparison retains 490 complete months, February 1980 through
November 2020. January 1980 lacks the previous December close; December 2020
ends at the archived final daily price, 2020-12-30, because the Yahoo upper
endpoint is exclusive. These partial months are excluded, without changing
prices or substituting factor observations. The original cumulative corner-portfolio plot has its own
July 1927--December 1999 window; it is not the regression sample.

The block `asset-history-comparisons` reproduces the comparisons in Chapter 12.
`factor_history.csv` retains each plot's dates, growth indices, quartiles and
counts of moves beyond 10% in either direction. `factor_pairs.csv` uses
matched months for correlations and opposite signs. `factor_episodes.csv`
compounds over the specified months, including both endpoints. Returns in
these files are decimals. Use `ff3_momentum.csv` or `all_factors.csv` to
inspect individual months and `fund_capm_aug.csv` for the fund residuals.
`similar_market_betas.csv` breaks down the ME2 BM4 minus ME5 BM3 mean excess
return difference into alpha and FF3 contributions in monthly percentage points.

The author-approved T02 correction makes `time_series_source_fit` use
percentage units for the complete fitted average, including alpha.
The intercept multiplier is 100, like the conversion already applied to
factor means; estimated coefficients remain in their original decimal units.
The FF3 and FF3-plus-momentum plots compare that fitted average with observed
average excess returns on the same percent scale. With OLS, an intercept and
the same sample, their equality follows from the zero sample-mean residual.
These are accounting checks, not evidence that factor exposures price assets.

SDF-GMM uses `m = 1 - b'f`, identity weighting followed by the inverse of a
centered Newey-West long-run moment covariance with Bartlett weights. The
bandwidth rule is `floor(4 * (T / 100)^(2 / 9))`: six monthly lags for both the
1,128-month and 690-month samples. Lag covariances use divisor T, with no
prewhitening or finite-sample adjustment. This rule is set by sample length,
without selecting a bandwidth to obtain a particular test outcome.

The same first-stage HAC matrix enters its coefficient sandwich covariance,
the second-stage weighting, and the two-step efficient coefficient covariance.
There is no iterative reweighting. First-stage loadings and fitted values remain
unchanged; the second-stage estimates and their downstream diagnostics change.
The generalized-inverse tolerance remains 1e-10; formal inference additionally
requires full-rank moments and identified loadings, checked before stage 2.

Both rows retain the identity and HAC quadratic criteria as descriptive
quantities. `j_statistic` and `p_value` are NA for the identity-weighted first
stage. Only stage 2 reports the overidentification test with N-K degrees of
freedom; its p-value uses `pchisq(..., lower.tail = FALSE)` to avoid subtractive
cancellation. HAC addresses serial covariance under the usual stationary,
weak-dependence and large-sample GMM conditions; it is not a finite-sample or
structural-stability guarantee. Coefficient standard errors use the standard
correctly specified GMM asymptotic formulas, not a misspecification-robust theory.

The fixed CRSP 202607 controls now correspond to this HAC calculation, checked
independently from archived return and factor matrices. Historical zero-lag
controls are preserved in the private verification history, separate from this
reference. No provider data, estimation window or factor specification changed.
The linear SDF is not constrained to be positive. The beta cross-section has
an intercept plus three slopes, while FF3 SDF has three loadings, so their
raw error comparison is descriptive across different parameterizations.

Before T02, the 69 objects and all 44 table payloads were compared exactly
with a separate execution of the original chapter using archived official
responses. T02 deliberately changes only the two first-pass fitted-average
objects and their associated plotting limits. The fitted regressions,
coefficient/model audit records, later tests, all 44 table payloads, input
vintages and model windows remain unchanged. The correction was checked
from the saved coefficients without re-estimation, including the independent
identity that the corrected prediction equals its former value plus
99 times alpha. Historical replication evidence refers to the pre-correction
source; the current helper implements the corrected units.

## Optional new downloads

```sh
Rscript chapters/linear-factor-models/download-data.R
```

This retains the original provider download workflow with
`User-Agent: Mozilla/5.0`. It stores new ZIPs, CSVs and provenance in a separate
new directory and refuses to replace an existing nonempty directory. Keep the
configured proxy and CA trust. New provider responses can revise past data:
the tested current French response declares CRSP 202609, not the reference
202607. New responses are an explicit new analysis, not the reference run.

## Reproduce the three-dimensional surface and rotation

The original PNG and MP4 are retained under `reference/`. The unchanged
`render-surface.R` regenerates them from the same 25 computed mean returns.
It was separately run and visually checked with an isolated graphics runtime;
the numerical surface data agree exactly with the source CSV. Reproduced
pixels/video bytes need not equal the historical rendering.

First restore `environment/graphics-conda-linux-64.lock` to a separate Linux
x86_64 environment, for example `judgment-graphics`. Use the [earlier Linux environment](../../environment/legacy.md)'s compiler toolchain to install the pinned compatibility override:

```sh
micromamba create -n judgment-graphics -f environment/graphics-conda-linux-64.lock
# Set graphics_prefix to the absolute path of that environment.
# Set graphics_overrides to a new writable directory outside its base library.
LIBRARY_PATH="$graphics_prefix/lib" \
PKG_CONFIG_PATH="$graphics_prefix/lib/pkgconfig" \
R_LIBS_USER="$graphics_prefix/lib/R/library" \
micromamba run -n judgment-results Rscript --vanilla \
  environment/install-graphics-compatibility.R "$graphics_overrides"
```

The override pins CRAN rayshader 0.37.3 with a verified SHA-256 source hash.
It is compatible with the locked rayimage, rayvertex and rayrender versions;
the newer rayshader in the graphics binary lock requires newer versions than
that lock supplies. Keep this override first in the graphics library path.
The tested inventory is `environment/graphics-r-packages.tsv`.

An X server with software OpenGL is needed. On headless Linux, use Xvfb and run:

```sh
R_LIBS_USER="$graphics_overrides:$graphics_prefix/lib/R/library" \
LIBGL_ALWAYS_SOFTWARE=1 \
xvfb-run -a "$graphics_prefix/bin/Rscript" --vanilla \
  chapters/linear-factor-models/render-surface.R \
  output/linear-factor-models/portfolio_surface_data.csv \
  output/linear-factor-models/figures/ff-p25-surface.png \
  output/linear-factor-models/figures/ff-p25-surface.mp4
```

The test used Xvfb 21.1.16 and Mesa software rendering. A running local X server
with `DISPLAY` set can replace `xvfb-run`. The original script generates 240
frames at 30 fps and takes the preview from the rotation. The separate graphics
environment does not alter the financial numerical runtime.

The five-factor SDF uses `portfolio_ff5_factor_data`, joined directly to all five native FF5 factors and native RF. The seven-series descriptive panel retains its original mixed-source construction to preserve the FF3 and momentum benchmarks. The earlier mixed-source FF5 J-control 54.30082718859264 is historical; the adopted native control is 54.302009041950676, with the same 690 months, 25 assets and six-lag Bartlett HAC. Regression residual checks use `lmtest::bgtest(..., order=10, type="Chisq", fill=NA)` conditional on the original market regression. The pinned environment already includes lmtest 0.9-40.

`ff_window_comparison.csv` contains the three time-series fits for each of
the 25 portfolios. `ff_window_corners.csv` gives the two rows of portfolios
used in the book across the three fits. The common-window FF3 and FF5 fits
share the return, RF, market and HML observations. FF5 uses SMB5, RMW and
CMA. `ff_market_control.csv` reports differences between the native market
series over the common window.

The industry transfer checks are saved in `industry_transfer_table.csv`,
`industry_transfer_errors.csv` and `size_transfer_errors.csv`. The two sets
use the same 690 months. The 25 size–value assets alone determine the beta
prices and the two FF3 SDFs reported in `transfer_coefficients.csv`. Industry
exposures are in `industry_betas.csv`. `industry_source.csv` identifies the
separate official archive. The SDF error is the mean pricing moment divided
by the mean SDF. Both types of error enter the tables in monthly percentage
points. See `data/README.md` for the older vintage used for the training assets.

## Common-sample pricing restrictions and supplementary inference

`cochrane-bridges.R` adds calculations on the unchanged January 1927–December
2020 panel of 25 portfolios. `beta_comparison` retains the common return and
factor matrices, first-pass OLS coefficients, and three mean-return fits:
traded-factor means, freely fitted intercept/prices, and zero intercept with
three freely fitted prices. All reported comparison R-squared values use
the same centered total sum of squares. The original `lm()` object and its
conventional output remain unchanged.

`alpha_hac` tests the 25 FF3 time-series alphas jointly with an asymptotic
Wald statistic. It maps joint OLS scores to intercept influences and applies
the same centered six-lag Bartlett HAC rule to their 25-column series.
This accounts for estimation of the slopes and cross-portfolio and serial
dependence under stationary, weak-dependence and central-limit conditions;
it is not the normal-i.i.d. finite-sample GRS F-test.

`beta_precision` differentiates both the first-pass OLS equations and the
second-pass normal equations, including the design-variation term when
pricing residuals are nonzero. The resulting four-column influence series
is treated jointly with HAC. These standard errors describe sampling
uncertainty of the fitted two-pass coefficients; they do not establish
correct economic specification or finite-sample reliability. The original
OLS F-statistic tests three zero slopes, not zero pricing errors.

`sdf_bridge_first` and `sdf_bridge_second` use covariance divisor T, not T−1,
to verify the exact sample identities. With m=1−b'f and mean m=1−mean(f)'b,
the implied beta prices are Sigma_f b / mean(m). Moment errors g and
beta-representation return errors differ by that mean multiplier. Existing
SDF estimates, HAC matrices, standard errors and tables are preserved;
no standard errors for transformed beta prices are asserted.

The additional `asset-ff3-return-errors` block uses those same estimates and
1,128 months. `ff3_return_errors.csv` has a row per method and portfolio.
For each SDF, compare `raw_moment_pp / mean_m` with `return_error_pp`. The
fitted mean in percent is the observed mean less that return error. The
beta rows already use return units and have no corresponding SDF columns.
`ff3_return_summary.csv` gives the four fits on this common scale, including
the zero-intercept beta comparison. `ff3_small_spread.csv` decomposes SMALL HiBM
less SMALL LoBM at each set of fitted prices. `ff3_error_concentration.csv`
checks how many errors shrink in absolute value and the share of squared
errors contributed by SMALL LoBM under each weighting. These comparisons
leave the original GMM objectives, inference and plotted errors unchanged.

`weighting_example` is explicitly hypothetical. Its two error vectors use
one fixed long-run covariance with correlation 0.95; Q excludes T and has
no reported test p-value. `momentum_increment` is empirical: the restricted
and unrestricted systems use the same 25 assets, dates and W from the
four-factor first-stage HAC calculation. It checks equality of the common-W
criterion difference and the linear-model Wald statistic. Its chi-square
reference is nominal under correctly specified GMM. The full four-factor
model itself rejects the overall pricing restrictions at 5%, so this is not
a misspecification-robust selection test or evidence of a complete risk story.
The original model-specific J-statistics are not mechanically subtracted.

No Fama–MacBeth estimation, new assets, new data vintage, or conditional
pricing system is introduced. The reference textbook PDF is not part of
this results package.

The `asset-ff3-hml-residualization` block uses the fitted FF3 model frame for
`SMALL LoBM` to remove the intercept, market and size components from both
monthly excess returns and HML. Its residualized slope reproduces the
original HML coefficient on the same 1,128 months. The one-row result
`hml_residualization` is exported with the existing fits and inference.
