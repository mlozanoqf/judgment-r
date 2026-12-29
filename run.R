# Rscript run.R 15
local({
  script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1L])
  # Some Rscript builds encode spaces in the --file argument.
  if (!file.exists(script)) script <- gsub("~+~", " ", script, fixed = TRUE)
  project <- dirname(normalizePath(script, winslash = "/", mustWork = TRUE))
  source(file.path(project, "start.R"), local = TRUE)
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) > 1L) stop("Usage: Rscript run.R [chapter-number | module | --check]")
  if (!length(args)) {
    print(list_chapters(), row.names = FALSE)
  } else if (identical(args, "--check")) {
    check_setup()
  } else {
    start_chapter(args, open = FALSE)
  }
})
