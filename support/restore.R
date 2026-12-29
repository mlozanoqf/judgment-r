# Sourced by start.R. Chapter execution never updates the library.
restore_packages <- function() {
  if (getRversion() != "4.6.2")
    stop("Select R 4.6.2 and reopen Judgment.Rproj before restoring the reference library.")
  lock <- file.path(project, "renv.lock")
  if (!file.exists(lock) || !file.exists(file.path(project, "renv", "activate.R")))
    stop("Extract the whole download, including renv.lock and the renv folder.")
  if (!requireNamespace("renv", quietly = TRUE) ||
      !identical(normalizePath(.libPaths()[1L], winslash = "/"),
                 normalizePath(renv::paths$library(project = project), winslash = "/",
                               mustWork = FALSE))) {
    stop("Open Judgment.Rproj, allow renv to start and retry. See README.md for setup help.")
  }
  if (.Platform$OS.type == "windows") {
    source(file.path(project, "support", "windows.R"), local = TRUE)
    prepare_windows_packages(project)
  }
  renv::restore(project = project, prompt = FALSE)
  state <- check_setup()
  if (anyNA(state$installed) || any(state$installed != state$reference))
    stop("Some packages still differ. Restart R and run check_setup() before using the results.")
  prepare_sources()
  invisible(state)
}
