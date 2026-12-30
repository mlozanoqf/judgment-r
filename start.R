# Start from Judgment.Rproj, or source this file by its full path.
local({
  source_paths <- vapply(sys.frames(), function(frame) {
    if (is.null(frame$ofile)) "" else as.character(frame$ofile)[1L]
  }, character(1))
  project <- dirname(normalizePath(tail(source_paths[nzchar(source_paths)], 1L),
                                   winslash = "/", mustWork = TRUE))
  source(file.path(project, "support", "chapter-report.R"), local = TRUE)

  chapter_choices <- function() {
    utils::read.csv(file.path(project, "chapter-map.csv"),
                    colClasses = "character", fileEncoding = "UTF-8")
  }

  source(file.path(project, "support", "reader-paths.R"), local = TRUE)
  chapter_home <- if (file.exists(file.path(project, "chapters", "README.md")))
    file.path(project, "chapters") else project

  rscript <- function() {
    file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  }

  check_setup <- function() {
    chapters <- chapter_choices()
    modules <- unique(chapters$results_module[nzchar(chapters$results_module)])
    scripts <- file.path(chapter_home, modules, "run.R")
    if (!file.exists(rscript())) stop("Rscript is missing from the current R installation.")
    if (any(!file.exists(scripts))) {
      stop("Extract the complete project folder. Missing runners: ",
           paste(basename(dirname(scripts[!file.exists(scripts)])), collapse = ", "))
    }
    if (!file.exists(file.path(project, "result-index.csv"))) {
      stop("result-index.csv is missing. Extract the complete project folder.")
    }
    reference <- read.delim(file.path(project, "environment", "packages-4.6.2.tsv"),
                            colClasses = "character")
    installed <- utils::installed.packages(noCache = TRUE)
    position <- match(reference$Package, installed[, "Package"])
    versions <- installed[position, "Version"]
    absent <- is.na(position)
    different <- !absent & versions != reference$Version
    cat("R ", as.character(getRversion()), " on ", R.version$platform, "\n", sep = "")
    cat(length(modules), "chapter programs found.\n")
    if (getRversion() != "4.6.2")
      message("The reference uses R 4.6.2. Select that R version before restoring packages.")
    if (any(absent)) message("Missing: ", paste(reference$Package[absent], collapse = ", "))
    if (any(different)) message("Version differences: ", paste(
      sprintf("%s (%s, expected %s)", reference$Package[different], versions[different],
              reference$Version[different]), collapse = ", "))
    if (any(absent | different)) {
      message("For the full library run restore_packages() from Judgment.Rproj. ",
              "Chapter 15 can run with base R alone.")
    } else if (getRversion() == "4.6.2") {
      cat("All", nrow(reference), "package versions match the reference.\n")
    }
    invisible(data.frame(package = reference$Package, reference = reference$Version,
                         installed = versions, row.names = NULL))
  }

  source(file.path(project, "support", "restore.R"), local = TRUE)
  source(file.path(project, "support", "book-inputs.R"), local = TRUE)

  source(file.path(project, "support", "updates.R"), local = TRUE)
  make_work_folders()
  keep_earlier_paths()

  start_chapter <- function(chapter = NULL, open = interactive()) {
    if (dir.exists(file.path(update_home, "pending")))
      stop("Finish or recover the update before running a chapter. See the README.")
    all_chapters <- chapter_choices()
    chapters <- all_chapters[nzchar(all_chapters$results_module), , drop = FALSE]
    menu_labels <- book_headings(chapters)
    if (is.null(chapter)) {
      if (!interactive()) stop("Supply a chapter number or module name. Use list_chapters() for choices.")
      # A numbered list of options offsets the book numbers by the
      # unnumbered introduction. Accept the printed number itself.
      show_contents(prompt = FALSE)
      chapter <- trimws(readline('Chapter number, "unnumbered" for the introduction, or Return to cancel: '))
      if (!nzchar(chapter)) return(invisible(NULL))
      entry <- match(chapter, all_chapters$printed_chapter)
      if (!is.na(entry) && !nzchar(all_chapters$results_module[entry])) {
        message(book_headings(all_chapters)[entry], " (reading only)")
        related <- all_chapters$uses[entry]
        if (length(related) && nzchar(related))
          message("Use the reports for chapters ", gsub("/", ", ", related), ".")
        return(invisible(NULL))
      }
      return(start_chapter(chapter, open))
    } else {
      if (length(chapter) != 1L || is.na(chapter)) stop("Supply one chapter number or module name.")
      choice <- match(as.character(chapter), chapters$printed_chapter)
      if (is.na(choice)) choice <- match(as.character(chapter), chapters$results_module)
      if (is.na(choice)) {
        paths <- path_history()
        prior <- match(as.character(chapter), paths$prior)
        if (!is.na(prior)) choice <- match(paths$current[prior], chapters$results_module)
      }
      if (is.na(choice)) {
        if (as.character(chapter) %in% all_chapters$printed_chapter) {
          stop("Chapter ", chapter, " has no separate numerical program.")
        }
        stop("Unknown chapter ", chapter, ". Use list_chapters() for choices.")
      }
    }

    module <- chapters$results_module[choice]
    missing <- missing_inputs(book_inputs(chapters$printed_chapter[choice]))
    if (nrow(missing)) {
      stop("Missing reference files: ", paste(basename(missing$File), collapse = ", "),
           ". Run import_book_inputs() and select the ZIP for this edition.")
    }
    # From the project root a relative path also avoids Rscript's encoding
    # of spaces as ~+~ in --file on some installations.
    runner <- if (identical(chapter_home, project)) file.path(module, "run.R") else
      file.path("chapters", module, "run.R")
    if (!file.exists(file.path(project, runner))) stop("Missing chapter runner: ", runner)
    output <- file.path(project, "output")
    dir.create(output, showWarnings = FALSE)
    if (!dir.exists(output)) stop("Cannot open output directory: ", output)
    lock <- file.path(output, paste0(".", module, ".lock"))
    if (!dir.create(lock, showWarnings = FALSE)) {
      stop("A run is already in progress, or a previous run was interrupted. Lock: ", lock)
    }
    on.exit(unlink(lock, recursive = TRUE), add = TRUE)
    stage <- tempfile(paste0(".", module, "-"), tmpdir = output)
    if (!dir.create(stage)) stop("Cannot prepare output directory: ", stage)
    on.exit(unlink(stage, recursive = TRUE), add = TRUE)
    log <- file.path(stage, "execution.log")
    destination <- file.path(output, module)

    old_directory <- setwd(project)
    on.exit(setwd(old_directory), add = TRUE)
    cat("Running ", menu_labels[choice], " in a fresh R session.\n", sep = "")
    # --vanilla skips startup files. Pass the selected library to the child
    # even when RStudio and a terminal use different personal libraries.
    prior <- Sys.getenv("R_LIBS", unset = NA_character_)
    on.exit(if (is.na(prior)) Sys.unsetenv("R_LIBS") else Sys.setenv(R_LIBS = prior),
            add = TRUE)
    Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
    # The R sources are UTF-8. An older inherited Windows locale can turn
    # naïve and en dashes into different strings when the child sources them.
    if (.Platform$OS.type == "windows" && !l10n_info()[["UTF-8"]]) {
      prior_locale <- Sys.getenv("LC_ALL", unset = NA_character_)
      on.exit(if (is.na(prior_locale)) Sys.unsetenv("LC_ALL") else
                Sys.setenv(LC_ALL = prior_locale), add = TRUE)
      Sys.setenv(LC_ALL = ".UTF-8")
    }
    status <- suppressWarnings(system2(rscript(), c("--vanilla", shQuote(runner), shQuote(stage)),
                                      stdout = log, stderr = log))
    if (status != 0L || !file.exists(file.path(stage, "results.rds"))) {
      error_log <- paste0(destination, "-error.log")
      copied <- file.exists(log) && file.copy(log, error_log, overwrite = TRUE)
      if (file.exists(log)) message(paste(tail(readLines(log, warn = FALSE), 12L), collapse = "\n"))
      stop("Chapter run failed", if (copied) paste0(". See ", error_log) else ".")
    }
    write_chapter_report(project, module, chapters, stage, chapter_home)

    backup <- tempfile(paste0(".", module, "-previous-"), tmpdir = output)
    had_report <- dir.exists(destination)
    if (had_report && !file.rename(destination, backup)) stop("Cannot move previous output: ", destination)
    if (!file.rename(stage, destination)) {
      if (had_report && !file.rename(backup, destination)) {
        stop("Publishing failed. The previous output is at ", backup)
      }
      stop("Cannot publish the report to ", destination)
    }
    if (had_report) unlink(backup, recursive = TRUE)
    keep_earlier_outputs(module, destination)
    report <- normalizePath(file.path(destination, "chapter.html"), winslash = "/", mustWork = TRUE)
    cat("Your report is ready:\n", report, "\n", sep = "")
    if (open) utils::browseURL(report)
    invisible(report)
  }

  list_chapters <- function() {
    choices <- chapter_choices()
    choices[nzchar(choices$results_module), c("printed_chapter", "title", "results_module")]
  }

  source(file.path(project, "support", "study.R"), local = TRUE)
  export <- parent.env(environment())
  for (name in c("open_judgment", "open_chapter", "open_result", "check_setup", "restore_packages", "prepare_sources", "check_inputs", "fetch_book_inputs", "import_book_inputs", "list_chapters", "start_chapter",
                 "check_for_updates", "update_judgment", "undo_judgment_update")) {
    assign(name, get(name), envir = export)
  }
})
