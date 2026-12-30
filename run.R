# Rscript run.R 15
local({
  script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1L])
  # Some Rscript builds encode spaces in the --file argument.
  if (!file.exists(script)) script <- gsub("~+~", " ", script, fixed = TRUE)
  project <- dirname(normalizePath(script, winslash = "/", mustWork = TRUE))
  source(file.path(project, "start.R"), local = TRUE)
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) > 1L) stop("Usage: Rscript run.R [chapter-number | module | --check | --all]")
  if (!length(args)) {
    environment(start_chapter)$show_contents(prompt = FALSE)
  } else if (identical(args, "--check")) {
    check_setup()
    check_inputs()
  } else if (identical(args, "--all")) {
    # Never report a partial collection or a stale report as a fresh full run.
    if (any(check_inputs()$Status != "verified"))
      stop("Restore the missing or changed inputs before running the whole book.")
    programs <- unique(list_chapters()$results_module)
    for (module in programs) start_chapter(module, open = FALSE)
    setwd(project)
    source("support/verify-results.R", local = TRUE)
  } else {
    start_chapter(args, open = FALSE)
  }
})
