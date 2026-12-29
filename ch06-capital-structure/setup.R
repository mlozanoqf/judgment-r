cs_module_dir <- local({
  paths <- vapply(sys.frames(), function(frame) {
    if (is.null(frame$ofile)) "" else as.character(frame$ofile)[1]
  }, character(1))
  dirname(normalizePath(tail(paths[nzchar(paths)], 1L), mustWork = TRUE))
})
cs_data_dir <- file.path(cs_module_dir, "data")
source(file.path(cs_module_dir, "beta.R"), local = TRUE)
source(file.path(cs_module_dir, "model.R"), local = TRUE)
