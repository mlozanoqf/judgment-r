bv_module_dir <- local({
  paths <- vapply(sys.frames(), function(frame) {
    if (is.null(frame$ofile)) "" else as.character(frame$ofile)[1]
  }, character(1))
  dirname(normalizePath(tail(paths[nzchar(paths)], 1), mustWork = TRUE))
})
source(file.path(bv_module_dir, "..", "..", "support", "figure-theme.R"), local = TRUE)
source(file.path(bv_module_dir, "model.R"), local = TRUE)
source(file.path(bv_module_dir, "buyer.R"), local = TRUE)
