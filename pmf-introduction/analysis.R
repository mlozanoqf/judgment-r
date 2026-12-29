## ---- pmf-cran-catalogue ----
R_packages <- readRDS(file.path(pmf_intro_dir, 'data', 'cran-available-packages.rds'))
reference_date <- as.Date('2026-11-01')
stopifnot(is.matrix(R_packages), nrow(R_packages) > 0)
cran_summary <- paste('There are', nrow(R_packages),
                      'R packages available in CRAN as of', reference_date)
