# Run from the companion-r root; this chapter needs base R only.
pmf_intro_dir <- local({
  paths <- vapply(sys.frames(), function(frame) {
    if(is.null(frame$ofile)) '' else as.character(frame$ofile)[1]
  }, character(1))
  dirname(normalizePath(tail(paths[nzchar(paths)],1),mustWork=TRUE))
})
