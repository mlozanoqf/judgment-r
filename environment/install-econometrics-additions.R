# Run from the project root after restoring conda-linux-64.lock.
# Optional argument: a separate writable R library directory.
local({
  args <- commandArgs(trailingOnly = TRUE)
  target <- if (length(args)) args[1] else .libPaths()[1]
  dir.create(target, recursive = TRUE, showWarnings = FALSE)
  .libPaths(c(target, .libPaths()))
  options(HTTPUserAgent = "Mozilla/5.0", download.file.method = "libcurl")
  inventory <- read.delim("environment/econometrics-additional-sources.tsv", stringsAsFactors = FALSE)
  for (i in seq_len(nrow(inventory))) {
    package <- inventory$Package[i]
    version <- inventory$Version[i]
    if (requireNamespace(package, quietly = TRUE) &&
        identical(as.character(packageVersion(package)), version)) next
    filename <- paste0(package, "_", version, ".tar.gz")
    tarball <- file.path(tempdir(), filename)
    result <- try(download.file(inventory$URL[i], tarball, mode = "wb", quiet = TRUE), silent = TRUE)
    if (inherits(result, "try-error") || !identical(result, 0L)) {
      archive <- paste0("https://cloud.r-project.org/src/contrib/Archive/", package, "/", filename)
      download.file(archive, tarball, mode = "wb", quiet = TRUE)
    }
    actual <- digest::digest(file = tarball, algo = "sha256")
    if (!identical(actual, inventory$SHA256[i])) stop("Source hash mismatch: ", filename)
    install.packages(tarball, repos = NULL, type = "source", lib = target)
    stopifnot(identical(as.character(packageVersion(package, lib.loc = target)), version))
  }
  cat("Recorded econometrics additions are installed in", normalizePath(target), "\n")
})
