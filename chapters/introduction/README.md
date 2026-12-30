# Introduction

Use `open_chapter("unnumbered")` for an editable copy. Use `start_chapter("unnumbered")` for the reference report in `output/introduction/chapter.html`.

From the project folder, in a fresh R session:

```sh
Rscript chapters/introduction/run.R
```

Base R is sufficient. The original `available.packages(filters = "duplicates",
repos = "https://cran.rstudio.com")` query was executed once on 2026-11-01
with the recorded reference R version. Its complete returned matrix is frozen
under data/; the run reports its 25,608 rows and retrieval date, and exports
results.rds, cran-summary.txt and session-info.txt. No network is needed for
reference reproduction. The two objects exactly match the original live query.

The optional download-data.R repeats the original live request into a separate
new directory. Counts depend on the repository date, R version and package
filters. The snapshot is not a claim about today's live catalogue on a later run.
This companion reproduces the example's results and does not render the book.
