# Restore graphics-conda-linux-64.lock first. Supply a separate writable R library.
local({
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 1) stop("Supply a writable override library directory.")
  target <- args[[1]]
  dir.create(target, recursive = TRUE, showWarnings = FALSE)
  options(HTTPUserAgent = "Mozilla/5.0", download.file.method = "libcurl")
  file <- tempfile(fileext = ".tar.gz")
  url <- "https://cloud.r-project.org/src/contrib/Archive/rayshader/rayshader_0.37.3.tar.gz"
  download.file(url, file, mode = "wb", quiet = TRUE)
  hash <- digest::digest(file = file, algo = "sha256")
  stopifnot(identical(hash, "2091c2dd4a9a100bb8af4e3a93cfb3107ebc98c8a9d40d4050e2147be7815882"))
  install.packages(file, repos = NULL, type = "source", lib = target)
  stopifnot(identical(as.character(packageVersion("rayshader", lib.loc = target)), "0.37.3"))
})
