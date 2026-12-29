# CRAN typically serves only the newest Windows build. Keep the verified
# releases in the project cellar so renv can install older ones without a compiler.
prepare_windows_packages <- function(project) {
  if (R.version$arch != "x86_64")
    stop("These binaries require 64-bit R for Windows on x86-64.")
  packages <- read.delim(file.path(project, "environment", "windows-4.6.2.tsv"),
                         colClasses = "character")
  records <- renv::lockfile_read(file.path(project, "renv.lock"))$Packages
  versions <- vapply(records, function(x) x$Version, character(1))
  stopifnot(!anyDuplicated(packages$Package), setequal(packages$Package, names(records)),
            all(packages$Version == versions[packages$Package]))
  installed <- installed.packages(noCache = TRUE)
  pos <- match(packages$Package, installed[, "Package"])
  packages <- packages[is.na(pos) | installed[pos, "Version"] != packages$Version, ]
  if (!nrow(packages)) return(invisible(NULL))
  cellar <- file.path(project, "renv", "cellar")
  dir.create(cellar, recursive = TRUE, showWarnings = FALSE)
  binary <- packages$Date != "source"
  names <- paste0(packages$Package, "_", packages$Version, ifelse(binary, ".zip", ".tar.gz"))
  urls <- ifelse(binary,
    paste0("https://packagemanager.posit.co/cran/", packages$Date,
           "/bin/windows/contrib/4.6/", names),
    paste0("https://cran.r-project.org/src/contrib/Archive/", packages$Package, "/", names))
  paths <- file.path(cellar, names)
  previous <- options(timeout = max(300, getOption("timeout")))
  on.exit(options(previous), add = TRUE)
  verified <- function(files, hashes) {
    actual <- tools::sha256sum(files)
    !is.na(actual) & actual == hashes
  }
  missing <- which(!file.exists(paths))
  if (length(missing)) {
    message("Fetching ", length(missing), " reference packages. Keep this session open.")
    for (batch in split(missing, ceiling(seq_along(missing) / 8))) {
      tmp <- paste0(paths[batch], ".part")
      try(utils::download.file(urls[batch], tmp, method = "libcurl", mode = "wb",
                               quiet = TRUE), silent = TRUE)
      good <- verified(tmp, packages$SHA256[batch])
      file.rename(tmp[good], paths[batch][good])
      unlink(tmp)
    }
  }
  bad <- !verified(paths, packages$SHA256)
  if (any(bad)) {
    # Leave any manually supplied files intact for diagnosis.
    stop("Missing or unverified package archives in renv/cellar: ",
         paste(names[bad], collapse = ", "),
         ". Check your connection and the listed files, then rerun restore_packages().")
  }
  message("Verified ", nrow(packages), " archived packages for Windows.")
  invisible(paths)
}
