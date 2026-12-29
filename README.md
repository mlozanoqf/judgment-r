# Topics in Quantitative Finance — R companion

**Methods, Applications, and Judgment** · Martín Lozano

Run the book's calculations on your computer and open a local report for
each chapter. Each report links numbered tables and figures to the R code
and output files. The printed listings concentrate on the reasoning. The
download includes the complete programs, their helpers and a project that
runs them in order. You can begin without copying any code from the PDF.

See [what each chapter recomputes](REPRODUCIBILITY.md) for the inputs,
source checks and a worked example using the daily risk forecasts.

## Open the project

1. Install [R 4.6.2](https://cran.r-project.org/) and, if you prefer an
   interactive editor, [RStudio Desktop](https://posit.co/download/rstudio-desktop/).
   RStudio uses an existing installation of R. The command `R.version.string`
   in its Console shows the version in use.
2. Go to [the GitHub repository](https://github.com/mlozanoqf/judgment-r).
   Choose **Code → Download ZIP** and extract all files into a writable
   directory. Cloning is optional. Keep all subfolders and hidden files
   together. You do not need to connect RStudio to GitHub. See
   [Reference inputs](#reference-inputs) for data access by chapter.
3. Double-click **Judgment.Rproj** in the extracted folder. The directory
   containing that file, `start.R` and `renv.lock` is the project root.
   Start with a short path such as `C:/Judgment` on Windows. Allow RStudio
   to load the project profile. On first opening, `renv` may need the
   Internet to install itself. A message about unsynchronized packages is
   normal before the first restoration.

## See a result before installing the full library

In the **RStudio Console**, run

```r
source("start.R")
start_chapter(15)
```

The first line loads the reader commands. The second runs the cash-flow
calculations in a fresh session. The calculations in Chapter 15 require
only base R. If you need a first run without Internet access, use
`Rscript --vanilla run.R 15` in a terminal at the project root.

R prints the path to the report and, in an interactive session, asks the
browser to open it. You can open
`output/ch07-valuing-cash-flows/chapter.html` directly. Find **Table 15.10**
under **Book results**. Follow **Result code** to see how the four payments
are calculated and **Output** to open `quarterly-loan.csv`. The last payment
is in month 12. Sum the principal column to recover the initial USD 100.
Each payment is about USD 26.92. Use the unrounded amounts when checking
the final balance.

## Restore the project library once

With an Internet connection, run the following from the same project.

```r
source("start.R")
restore_packages()
check_setup()
```

The lockfile records **R 4.6.2 and 225 package versions**. The restore
uses a project library, leaving other projects' package choices alone.
It can take several minutes. The version check reports missing or
different packages and leaves the installation unchanged. After a restart,
load `start.R` again. You only need to restore again for a changed lockfile
or a missing or different package. Avoid updating packages mid-exercise.

- **Windows x86-64.** The helper retrieves archived builds from dated Posit
  Public Package Manager snapshots and the R-only source of `tidymodels`
  from the CRAN archive. It checks each download against
  [the SHA-256 inventory](environment/windows-4.6.2.tsv) and installs the
  verified files directly into the project's `renv` library. This keeps
  Windows from trying to compile packages already supplied as binaries.
  Leave `renv/cellar` in place so a retry can reuse verified downloads.
- **Linux.** The reference runs used x86-64. Source installations may need
  compilers for C, C++ and Fortran and development libraries. On Debian
  these include `libcurl4-openssl-dev`, `libssl-dev`, `libxml2-dev`,
  `libgmp-dev`, `libglpk-dev` and `coinor-libsymphony-dev`. Read the
  first missing-header or linker message if a build stops.
- **Other platforms.** The lockfile records R packages. R itself, system
  libraries, external executables and fonts depend on your platform.
  The Windows binary inventory is for x86-64 only. The separate optional
  3D rendering environment is described in the
  [factor-model guide](ch04-asset-pricing/README.md).

## Reference inputs

The project contains all the data used in the book's calculations. Extract
the GitHub ZIP once. Leave the five Kenneth French archives, the ECB archive
and the Cboe sample compressed inside their folders. Once the R packages are
installed you can run all 20 programs offline, without data subscriptions,
API keys, separate downloads or a provider cache. Chapter 8 revisits results
from Chapters 3, 6 and 7. Chapters 12 and 13 share one program.

The [inventory](environment/book-inputs.tsv) records each input path, its
SHA-256 fingerprint and the chapters that use it. Shared files count once.
The 86 files include data, provenance, reference checks and simulation
states. The programs also use the assumptions specified in their R code.

```r
source("start.R")
check_inputs()         # expect 86 of 86 reference inputs verified
check_inputs(6)        # six data files and the initial random state
start_chapter(6)
```

A status of `different` means the bytes changed. Even a change in file
format or metadata can do that. A chapter stops before replacing a report
if a required inventory file differs. The file checks establish the inputs
used. Running the program and checking its results are separate steps.

| Chapter | Files | What to look for |
|---|---:|---|
| Introduction | 2 | Historical CRAN catalogue and provenance. |
| 1 | 10 | [Apple and S&P 500 requests](pmf-financial-data/data/README.md), payroll releases, oil prices and exchange rates. |
| 2 | 6 | [Prices for AMZN, GOOG, META and NFLX](pmf-prices-returns/data/provider-manifest.json), including the preceding December close. |
| 3 | 3 | [Apple daily observations](pmf-robotrader/data/provider-manifest.json) and a check on dates, votes and trading results. |
| 4 | 6 | [Visa, Mastercard, ten stocks and the S&P 500](pmf-return-beta/data/provider-manifest.json), plus the [total return index](pmf-return-beta/README.md). |
| 5 | 3 | [The earlier allocation sample](pmf-allocation/data/provider-manifest.json) and simulation state. |
| 5 and 6 | 5 | [Four daily indices and the ECB exchange rates](pmf-value-at-risk/data/modern-market-sources.md). Both programs calculate their results from these observations. |
| 6 | 2 | [The original 502-row panel](pmf-value-at-risk/data/dataR.txt) for the 2008 case and simulation state. |
| 7 | 2 | Demonstration message and random state. The program generates key pairs in memory. |
| 9 and 10 | 2 | [Monthly wholesale sales and NNAR state](support/forecast-sales/README.md). |
| 11 | 5 | [S&P 500 closing levels](ch03-garch/data/README.md) for estimation and the two evaluation windows. |
| 12 and 13 | 11 | [FF3, FF5, momentum, 25 portfolios and FCNTX](ch04-asset-pricing/data/README.md) plus [12 industries](ch04-asset-pricing/data/industry-manifest.csv). |
| 14 | 0 | The hypothetical amounts and policies are specified in the code. |
| 15 | 1 | The dated Treasury curve used with the bond. |
| 16 | 14 | [Equity and Treasury observations](ch06-capital-structure/beta-sources.md), filings and sector data. |
| 17 | 10 | [Financial statements, operating assumptions and comparables](ch05-business-valuation/data/ORLY-SOURCES.md). |
| 18, 19 and 20 | 3 | One initial random state per chapter. |
| 19 and 21 | 1 | [Cboe DataShop snapshot](if-option-properties/README.md#spxw-demonstration-snapshot) shared by the surface fit and the hedge comparison. |

**Keep the edition intact.** The four original French archives use CRSP
202607. The 12-industry extension uses CRSP 202609. Replacing them with
newer files can change estimated prices of risk even when the last month
in a regression stays the same. Keep new research in a separate copy.
To repair missing files, use `import_book_inputs()` and select the project's
ZIP. The importer checks the bytes before copying and leaves existing
files alone. If a file has changed, extract a fresh copy in another folder.

The data are included for replication of this edition. Consult the
[Yahoo terms](https://legal.yahoo.com/us/en/yahoo/terms/otos/index.html), [Cboe terms](https://www.cboe.com/terms/)
and the [Kenneth French Data Library](https://mba.tuck.dartmouth.edu/pages/faculty/ken.french/data_library.html)
before any other use. The code distribution grants no additional rights
to redistribute third-party data. Chapter 7 [creates temporary keys](pmf-blockchain/README.md)
in memory on each run.

### Rebuild the additional market examples from provider records

```r
source("start.R")
start_chapter(16)
start_chapter(19)
start_chapter(21)
```

Chapter 16 constructs the monthly returns and fits all six regressions.
Both options programs read the same original ZIP and match quotes before
fitting the surface. You can start either one first. The earlier command
`prepare_sources()` now checks the bundled files locally. There is no
separate data installation or mode to select.

**To repeat the standard runs**, run `Rscript run.R --all` in a terminal at the
project root after restoring the library. This checks the inputs first and
stops if any are missing or different. It runs the 20 programs in order and
checks selected results against the book. This can take a long time. To
work on just one chapter, use the menu below. Only the inputs for that
chapter are checked.

## Choose a chapter and inspect the output

```r
source("start.R")
list_chapters()
start_chapter()       # select from the menu
start_chapter(9)      # or use a printed chapter number
```

Use [RESULTS.md](RESULTS.md) to look up a table or figure and
[chapter-map.csv](chapter-map.csv) to match printed numbers to program
folders. The unnumbered introduction runs with `start_chapter("unnumbered")`.
Chapter 8 draws on Chapters 3, 6 and 7. Chapters 12 and 13 share one run
because the second pass uses estimates from the first. Either number opens
the combined report. There are 20 distinct programs across all four parts.

A successful run replaces that chapter's `output/<module>/` folder.
Keep the files for any interactive HTML plot together. For numerical
comparisons use the CSVs or the full-precision objects in `results.rds`.
The report links to a specific calculation where available. Some items
use an entire analysis or a derivation in the book. Save your own changes
and results separately before repeating a run.

Each module's `analysis.R` contains the ordered calculations. Where used,
`setup.R` loads dependencies and `helpers.R` holds reusable functions.
Follow the module's README to run individual listings after setup. Read
earlier assignments before running a later block on its own. No Quarto or
LaTeX installation is needed.

From a **terminal** at the project root, after restoration, use

```sh
Rscript run.R --check
Rscript run.R
Rscript run.R 15
Rscript support/verify-results.R
```

The last command tests selected numerical results for the reports already
generated. Append `all` to require every program. These checks include a
strict comparison of the Chapter 10 average forecast RMSE. Windows uses
the [recorded Windows result](ch02-machine-learning/README.md#check-a-run-on-another-platform)
and other systems use the Linux result, with the same tolerance of 0.000001
million USD. To check the selected models, combination and reported
RMSE on another platform, use `Rscript support/verify-results.R --decisions`.
That command shows both RMSEs before comparing to two decimal places.
It does not establish agreement of every intermediate estimate.
See the platform notes in [Chapter 5](pmf-allocation/README.md),
[Chapter 10](ch02-machine-learning/README.md) and
[Chapter 11](ch03-garch/README.md).

For a direct chapter run
such as `Rscript ch01-fpp3/run.R`, look in the module's own `output/`
directory. These lower-level commands omit the reader report. Where
a printed command includes `--vanilla`, omit that flag to let R load
the project library. The flag is appropriate for an environment with the
required packages already on its default library paths.

## If something goes wrong

| Symptom | What to check |
|---|---|
| R cannot find `start.R` | Extract the whole ZIP, open `Judgment.Rproj` and run `getwd()`. The folder should contain `start.R`. |
| R cannot find `start_chapter` | Run `source("start.R")` in the current session. |
| Wrong R version or project library | Select R 4.6.2 in RStudio and restart the project. Check that `.Rprofile` and `renv/activate.R` were extracted. If needed run `source("renv/activate.R")` at the project root. |
| `renv` reports an out-of-sync project after setup | Run `source("start.R")` and `check_setup()`. Restore if versions differ. If all 225 match, inspect `renv::status()`. Its scan can miss packages loaded by name and flag `av`, `rgl` and `rayshader` from the separate [graphics environment](ch04-asset-pricing/README.md). Keep the edition lockfile intact. |
| Packages are missing or differ | Run `check_setup()`, then `restore_packages()`. Restart R before trying the chapter again. |
| Download or checksum error | Check connectivity, space, your proxy and certificates. Move a damaged archive named in the message out of `renv/cellar` and retry. Keep TLS and checksum verification enabled. |
| A chapter needs archived inputs | Run `check_inputs()` and follow **Reference inputs** above. |
| Windows cannot create files | Use a short writable folder outside synchronized or protected directories. Close open output files before rerunning. |
| A run stops or the browser stays closed | Read `output/<module>-error.log`. A previous successful report may still be present. For a successful run, open the printed HTML path. |
| A lock remains after interruption | Confirm no run of that chapter is active. Remove only the specific empty lock directory named in the message. |

For a reproducible problem report include the chapter, first error,
`R.version.string`, `check_setup()` output and, if present, the chapter's
`session-info.txt`. Do not include credentials or private data.
The [earlier Linux instructions](environment/legacy.md) are retained for
comparison with R 4.5.3.

For the maintenance exercise in the opening guide, use the
[worked change of assumption](ch07-valuing-cash-flows/README.md#change-the-maintenance-quote-in-the-opening-guide)
with the flows from your Chapter 15 run.
