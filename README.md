# Topics in Quantitative Finance — R companion

**Methods, Applications, and Judgment** · Martín Lozano

[**Download the latest complete book (PDF)**](https://github.com/mlozanoqf/judgment-r/releases/latest/download/judgment.pdf)

For a matching pair, use **ZIP for this edition** in *Using the Book and
Companion Resources* in the downloaded PDF. Keep that PDF with your exercise.
The R updater leaves PDFs alone. [Earlier releases](https://github.com/mlozanoqf/judgment-r/releases)
remain available.

Run the book's calculations on your computer and open a local report for
each chapter. Each report links numbered tables and figures to the R code
and output files. The printed listings concentrate on the reasoning. The
download includes the complete programs, their helpers and a project that
runs them in order. You can begin without copying any code from the PDF.

Open the [chapter list](chapters/README.md) to follow the contents in book
order. A program and its results use the same short name. For example,
[1. Financial Data](chapters/financial-data/README.md) writes `wti-spot-prices.png`
to `output/financial-data/`. The [cash-flow program](chapters/valuing-cash-flows/README.md)
writes its tables to `output/valuing-cash-flows/`. Use the number in
your edition for the menu and the name for a file path.

See [what each chapter recomputes](REPRODUCIBILITY.md) for the inputs,
source checks and a worked example using the daily risk forecasts.

Already using the book? See [Keep your work and update the book](#keep-your-work-and-update-the-book).

## Open the project

1. Install [R 4.6.2](https://cran.r-project.org/) and, if you prefer an
   interactive editor, [RStudio Desktop](https://posit.co/download/rstudio-desktop/).
   RStudio uses an existing installation of R. The command `R.version.string`
   in its Console shows the version in use.
2. Use the companion ZIP supplied with your PDF or the edition link in its
   opening guide. For the latest **published** version, go to
   [the GitHub repository](https://github.com/mlozanoqf/judgment-r).
   Choose **Code → Download ZIP** there. Extract just one copy into a writable
   directory. You need neither Git nor a GitHub account. Keep all subfolders
   and hidden files together. You do not need to connect RStudio to GitHub. See
   [Reference inputs](#reference-inputs) for data access by chapter.
3. Double-click **Judgment.Rproj** in the extracted folder. The directory
   containing that file, `start.R` and `renv.lock` is the project root.
   Start with a short path such as `C:/Judgment` on Windows. Allow RStudio
   to load the project profile. On first opening, `renv` may need the
   Internet to install itself. A message about unsynchronized packages is
   normal before the first restoration.

## Open, run and change an example

Once the project is open, type **`open_judgment()`** in the Console. Choose a
part and chapter, then a table, figure or example by title. Use **Back** to
change your choice or **0** to exit. The commands load with the project
profile. If a command is missing, run `source("start.R")` once in that session.

You can also go straight to a result. **Before the full package installation**,
try `open_result("Table 15.10")`. Click **Source** in the editor. The four
quarterly payments and balances appear in the Console using base R.

**After restoring the library below**, enter these commands one at a time.
Click **Source** after each to run the script from the beginning.

```r
open_result("Table 5.4")
open_result("Figure 5.1")
open_chapter(5)
```

In the figure script, change `return_period <- "monthly"` to
`return_period <- "quarterly"`. Click **Source** again. Compare the new
table in the Console and the four points in **Plots**. Save your changes.
Every request creates a new numbered file in `my-work/exercises/`. Reopen
your own file in **Files** and run it again when you return.

The chapter script puts the calculations and captions together. Use the
editor's section menu and **Run** to work through it progressively.
`open_chapter()` and `open_result()` also offer menus. Some results require a
shared fit and may take time. Reading entries give the PDF page. Study
scripts show numerical data before typesetting. Interactive charts can
open in the Viewer. Restart R before switching between chapters if their
packages use the same function names. For the animated portfolio surface,
the exercise rebuilds the data and its color layer. Set `show_3d` to `TRUE`
only if you have the optional graphics tools described in the chapter guide.

## Run a reference report

Use `start_chapter(15)` in the Console. This runs the original cash-flow
program in a fresh session even if you changed your own copy.
For a first run offline, you can also use `Rscript --vanilla run.R 15` at
the project root.

R prints the path to the report and, in an interactive session, asks the
browser to open it. You can open
`output/valuing-cash-flows/chapter.html` directly. Find **Table 15.10**
under **Book results**. Follow **Result code** to see how the four payments
are calculated and **Output** to open `quarterly-loan.csv`. The last payment
is in month 12. Sum the principal column to recover the initial USD 100.
Each payment is about USD 26.92. Use the unrounded amounts when checking
the final balance.

## Restore the project library once

With an Internet connection, run the following from the same project.

```r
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
  [factor-model guide](chapters/linear-factor-models/README.md).

## Keep your work and update the book

**Where do I save my exercises?** When you open the project, R creates `my-work/` in your project. Use **File → New File → R Script** in
RStudio and save the script as `my-work/exercises/loan.R`. Put your own
assignments, projects, data and results in the other folders inside
`my-work/`. Keep a separate backup of your work as you would for any course.
A chapter run replaces its report in `output/`. An update leaves both
`output/` and `my-work/` alone.

After running Chapter 15, save these lines in your script. Click **Run**
on each line. After the second payment the balance is about USD 51.49.

```r
loan <- read.csv("output/valuing-cash-flows/quarterly-loan.csv")
loan$closing[loan$month == 6]
```

**When you come back**, open the same `Judgment.Rproj`. Open your saved
script and run it from the first line to read the table again. Change 6
to 9 to find the balance after the third payment. You can read existing
files offline. To regenerate them, load `start.R` and run `start_chapter(15)`.
Neither action checks for updates or reinstalls packages.

**Should I update?** Keep the ZIP that came with your PDF if you need its
exact data and results for an assignment. You can keep another edition in
a separate folder. To see what has changed on GitHub, go online and enter
these lines in the Console of your existing ZIP project.

```r
source("start.R")
check_for_updates()
```

R downloads a temporary copy for comparison. It shows the installed and
available reader editions, file changes, affected chapter folders, changes
to reference inputs and package requirements. Shared code can affect
several chapters. The reader edition counts releases of the R files.
A review ZIP may be newer than the public download. Compare it locally as explained below.
An edit to the PDF alone may leave the R files unchanged. The commands
update the R project on your computer. They do not replace your PDF or
upload your work. If you see `This copy is up to date.`, you are done.
You can stop here and continue working with your current files.

**To accept an update**, save your work, finish any chapter runs and close
other sessions using this folder. In the same Console enter

```r
update_judgment()
```

Read the fresh comparison. Choose **Yes** to install or **No** to keep your
copy. The updater checks the files, saves the previous book files and
replaces only the ones that changed. It reuses your project library. If
package requirements change, the normal restoration step can obtain missing
or different versions. A different required version of R calls for a separate
project. Git checkouts use Git instead of this ZIP updater.

Reopen the same `Judgment.Rproj` after an update. Confirm the setup, rerun
the chapter you need and then open your own script. Previously generated
reports describe the last run until you regenerate them.

```r
source("start.R")
check_setup()
check_inputs()
start_chapter(15)
```

If you only use base R for Chapter 15 you can defer the full library setup.
For an offline file comparison, supply a ZIP obtained directly from this
repository, for example `check_for_updates(file.choose())`. To install from
that ZIP use `update_judgment(file.choose())`. Use only trusted book ZIPs.
You may need internet access for a change in package requirements.

### Exercises saved under earlier folder names

Keep your original project and reopen it after updating. Load `start.R` to
recover earlier program paths from the verified backup. An old exercise
can still call a setup script at its original path or read an existing CSV.
Old results stay as they were. Running the chapter fills missing files in
the earlier output folder and places the current report under `output/`
using the new chapter name. To use current results in an old exercise,
save a separate copy under `my-work/` and use the current path shown by
the report. The updater never edits your script. Keep the hidden
`.judgment-updates/` backup and any files needed for your previous work.

### Earlier downloads without the update commands

After `source("start.R")`, run `exists("check_for_updates")`. If the
answer is `TRUE`, skip this step. To upgrade
the earlier ZIPs `09eeb2f` and `43cde40` once, download the current project
and extract it **in a separate folder**. Keep the original folder intact.
Open the **old** `Judgment.Rproj`. In its Console run

```r
source(file.choose())
```

Select **upgrade.R** at the top of the **new** official download.
Confirm that the path printed on screen is your old project before saying
yes. Reopen that original project and follow the checks above. Its packages
and personal files stay in place. If your download is older or unrecognized,
keep it and use a separate fresh project. Copy over your own scripts and
personal data only.

### If an update stops

- **A file was edited or a name is already in use.** Nothing is overwritten.
  Save your version under `my-work/`. Restore the book file from the ZIP of
  your installed edition, or move the conflicting personal file to `my-work/`.
  Retry the check. If in doubt, keep your folder and use a separate copy.
- **Connection or verification failed.** Keep your current files, check your
  connection and retry. Avoid extracting a new ZIP over an existing project.
- **Return to the previous files.** After a successful update, run
  `source("start.R")` and then `undo_judgment_update()` and confirm. The
  backup covers book files. Reopen the project, check the packages and
  restore them if needed. Rerun the chapter for the restored edition.
- **R was interrupted during installation.** Close other sessions. If a
  pending update is reported, run `source(".judgment-updates/pending/recover.R")`
  from the project root. Keep the backup if recovery reports a conflict.
  An interrupted first upgrade can be retried from the separate download
  after recovery.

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
| 1 | 10 | [Apple and S&P 500 requests](chapters/financial-data/data/README.md), payroll releases, oil prices and exchange rates. |
| 2 | 6 | [Prices for AMZN, GOOG, META and NFLX](chapters/prices-and-returns/data/provider-manifest.json), including the preceding December close. |
| 3 | 3 | [Apple daily observations](chapters/robotrader/data/provider-manifest.json) and a check on dates, votes and trading results. |
| 4 | 6 | [Visa, Mastercard, ten stocks and the S&P 500](chapters/return-co-movement-and-beta/data/provider-manifest.json), plus the [total return index](chapters/return-co-movement-and-beta/README.md). |
| 5 | 3 | [The earlier allocation sample](chapters/portfolio-allocation/data/provider-manifest.json) and simulation state. |
| 5 and 6 | 5 | [Four daily indices and the ECB exchange rates](chapters/value-at-risk/data/modern-market-sources.md). Both programs calculate their results from these observations. |
| 6 | 2 | [The original 502-row panel](chapters/value-at-risk/data/dataR.txt) for the 2008 case and simulation state. |
| 7 | 2 | Demonstration message and random state. The program generates key pairs in memory. |
| 9 and 10 | 2 | [Monthly wholesale sales and NNAR state](support/forecast-sales/README.md). |
| 11 | 5 | [S&P 500 closing levels](chapters/garch-volatility/data/README.md) for estimation and the two evaluation windows. |
| 12 and 13 | 11 | [FF3, FF5, momentum, 25 portfolios and FCNTX](chapters/linear-factor-models/data/README.md) plus [12 industries](chapters/linear-factor-models/data/industry-manifest.csv). |
| 14 | 0 | The hypothetical amounts and policies are specified in the code. |
| 15 | 1 | The dated Treasury curve used with the bond. |
| 16 | 14 | [Equity and Treasury observations](chapters/capital-structure/beta-sources.md), filings and sector data. |
| 17 | 10 | [Financial statements, operating assumptions and comparables](chapters/business-valuation/data/ORLY-SOURCES.md). |
| 18, 19 and 20 | 3 | One initial random state per chapter. |
| 19 and 21 | 1 | [Cboe DataShop snapshot](chapters/options-properties/README.md#spxw-demonstration-snapshot) shared by the surface fit and the hedge comparison. |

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
to redistribute third-party data. Chapter 7 [creates temporary keys](chapters/blockchain/README.md)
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

A successful run replaces that chapter's `output/<chapter-name>/` folder.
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
the [recorded Windows result](chapters/validation-and-ensembles/README.md#check-a-run-on-another-platform)
and other systems use the Linux result, with the same tolerance of 0.000001
million USD. To check the selected models, combination and reported
RMSE on another platform, use `Rscript support/verify-results.R --decisions`.
That command shows both RMSEs before comparing to two decimal places.
It does not establish agreement of every intermediate estimate.
See the platform notes in [Chapter 5](chapters/portfolio-allocation/README.md),
[Chapter 10](chapters/validation-and-ensembles/README.md) and
[Chapter 11](chapters/garch-volatility/README.md).

For a direct chapter run
such as `Rscript chapters/time-series-forecasts/run.R`, look in
`output/time-series-forecasts/`. These lower-level commands omit the reader report. Where
a printed command includes `--vanilla`, omit that flag to let R load
the project library. The flag is appropriate for an environment with the
required packages already on its default library paths.

## If something goes wrong

| Symptom | What to check |
|---|---|
| R cannot find `start.R` | Extract the whole ZIP, open `Judgment.Rproj` and run `getwd()`. The folder should contain `start.R`. |
| R cannot find `open_judgment`, `open_result`, `open_chapter` or `start_chapter` | Run `source("start.R")` in the current session. |
| Wrong R version or project library | Select R 4.6.2 in RStudio and restart the project. Check that `.Rprofile` and `renv/activate.R` were extracted. If needed run `source("renv/activate.R")` at the project root. |
| `renv` reports an out-of-sync project after setup | Run `source("start.R")` and `check_setup()`. Restore if versions differ. If all 225 match, inspect `renv::status()`. Its scan can miss packages loaded by name and flag `av`, `rgl` and `rayshader` from the separate [graphics environment](chapters/linear-factor-models/README.md). Keep the edition lockfile intact. |
| Packages are missing or differ | Run `check_setup()`, then `restore_packages()`. Restart R before trying the chapter again. |
| Download or checksum error | Check connectivity, space, your proxy and certificates. Move a damaged archive named in the message out of `renv/cellar` and retry. Keep TLS and checksum verification enabled. |
| A chapter needs archived inputs | Run `check_inputs()` and follow **Reference inputs** above. |
| Windows cannot create files | Use a short writable folder outside synchronized or protected directories. Close open output files before rerunning. |
| A run stops or the browser stays closed | Read `output/<chapter-name>-error.log`. A previous successful report may still be present. For a successful run, open the printed HTML path. |
| A lock remains after interruption | Confirm no run of that chapter is active. Remove only the specific empty lock directory named in the message. |

For a reproducible problem report include the chapter, first error,
`R.version.string`, `check_setup()` output and, if present, the chapter's
`session-info.txt`. Do not include credentials or private data.
The [earlier Linux instructions](environment/legacy.md) are retained for
comparison with R 4.5.3.

For the maintenance exercise in the opening guide, use the
[worked change of assumption](chapters/valuing-cash-flows/README.md#change-the-maintenance-quote-in-the-opening-guide)
with the flows from your Chapter 15 run.
