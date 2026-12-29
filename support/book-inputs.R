# File identity matters. A later release can revise years before the sample ends.
book_inputs <- function(chapter = NULL) {
  files <- read.delim(file.path(project, "environment", "book-inputs.tsv"),
                      colClasses = "character")
  if (anyDuplicated(files$File) || any(grepl("(^/|:|\\\\|(^|/)\\.\\.(/|$))", files$File)) ||
      !all(grepl("^[0-9a-f]{64}$", files$SHA256))) stop("Invalid reference manifest.")
  chapters <- chapter_choices()
  module <- sub("/.*", "", files$File)
  groups <- split(chapters$printed_chapter, chapters$results_module)
  stopifnot(all(module %in% names(groups)))
  files$Chapter <- unname(vapply(groups[module], paste, collapse = "/", FUN.VALUE = ""))
  if (!is.null(chapter)) {
    if (length(chapter) != 1L || !chapter %in% chapters$printed_chapter)
      stop("Use a printed chapter number or 'unnumbered'.")
    wanted <- if (chapter == "8") c("3", "6", "7") else as.character(chapter)
    files <- files[module %in% chapters$results_module[chapters$printed_chapter %in% wanted], ]
  }
  files
}

input_status <- function(files) {
  paths <- file.path(project, files$File)
  present <- file.exists(paths)
  result <- rep("missing", length(paths))
  if (any(present)) {
    ok <- tools::sha256sum(paths[present]) == files$SHA256[present]
    result[present] <- ifelse(!is.na(ok) & ok, "verified", "different")
  }
  result
}

check_inputs <- function(chapter = NULL) {
  files <- book_inputs(chapter)
  files$Status <- input_status(files)
  if (!nrow(files)) {
    message("No files from the reference inventory are needed for this chapter.")
  } else {
    print(data.frame(Chapter = files$Chapter, File = basename(files$File),
                     Status = files$Status), row.names = FALSE)
    cat(sum(files$Status == "verified"), "of", nrow(files), "reference inputs verified.\n")
    if (any(files$Status != "verified"))
      message("See the README under Reference inputs for sources and access requirements.")
  }
  invisible(files)
}

missing_inputs <- function(files) {
  status <- input_status(files)
  if (any(status == "different"))
    stop("Existing file differs from the edition. Nothing overwritten. Use a fresh copy: ",
         paste(files$File[status == "different"], collapse = ", "))
  files[status == "missing", , drop = FALSE]
}

install_inputs <- function(files, from) {
  target <- file.path(project, files$File)
  verified <- function(x) isTRUE(all(tools::sha256sum(x) == files$SHA256))
  if (length(from) != nrow(files) || !verified(from))
    stop("Inputs differ from the edition. Nothing installed.")
  for (folder in unique(dirname(target))) {
    if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE))
      stop("Cannot create the input directory: ", folder)
  }
  if (!all(file.copy(from, target, overwrite = FALSE)) || !verified(target))
    stop("Could not install all inputs. Run check_inputs() before retrying.")
  message("Installed ", nrow(files), " verified book inputs.")
  invisible(target)
}

# Accept an existing project archive, an extracted project, or a folder of
# authorized originals. Select by hash so identical basenames cannot collide.
import_book_inputs <- function(archive = file.choose(), chapter = NULL) {
  files <- missing_inputs(book_inputs(chapter))
  if (!nrow(files)) {
    message("All requested inputs are present and verified.")
    return(invisible(character()))
  }
  if (length(archive) != 1L || !file.exists(archive))
    stop("Select a local archive, reference file or directory.")
  if (dir.exists(archive)) {
    candidates <- unique(c(file.path(archive, files$File),
                           file.path(archive, "companion-r", files$File),
                           list.files(archive, full.names = TRUE)))
    candidates <- candidates[file.exists(candidates) & !dir.exists(candidates)]
  } else if (tools::file_ext(tolower(archive)) == "zip") {
    index <- utils::unzip(archive, list = TRUE)$Name
    if (anyDuplicated(index)) stop("Ambiguous ZIP entries.")
    # GitHub names the root after the selected branch or commit. Extract
    # only known input paths under one unambiguous project root.
    roots <- grep("^[[:alnum:]_.-]+/environment/book-inputs[.]tsv$", index, value = TRUE)
    if (length(roots)) {
      prefix <- sub("/.*", "", roots)
      if (length(roots) != 1L || prefix %in% c(".", "..")) stop("Invalid project root.")
      items <- intersect(paste0(prefix, "/", files$File), index)
      if (!length(items)) stop("No missing input matches this edition. Nothing installed.")
      stage <- tempfile("judgment-inputs-")
      dir.create(stage)
      on.exit(unlink(stage, recursive = TRUE), add = TRUE)
      utils::unzip(archive, files = items, exdir = stage)
      candidates <- file.path(stage, items)
    } else {
      # An individual French archive is itself a reference input.
      candidates <- archive
    }
  } else candidates <- archive
  if (!length(candidates)) stop("No local files found.")
  pos <- match(files$SHA256, unname(tools::sha256sum(candidates)))
  ok <- !is.na(pos)
  if (!any(ok)) stop("No missing input matches this edition. Nothing installed.")
  result <- install_inputs(files[ok, ], candidates[pos[ok]])
  if (!all(ok)) message(sum(!ok), " inputs still missing. Run check_inputs() for details.")
  invisible(result)
}

# Explicit network step. Only fetch a candidate from the documented source.
# Neither the publisher's credentials nor a connection to a private repo is used.
fetch_book_inputs <- function(chapter = 6) {
  files <- missing_inputs(book_inputs(chapter))
  if (!nrow(files)) return(check_inputs(chapter))
  if (length(chapter) != 1L) stop("Select one chapter.")
  if (chapter != 6)
    stop("Use a fresh project download to restore the archived files for this chapter.")
  source <- setNames("https://raw.githubusercontent.com/mlozanoqf/tutorial_pmf/297d4f1b943f40d692f183d24cb8cd01f4b76b57/dataR.txt",
                     "pmf-value-at-risk/data/dataR.txt")
  stage <- tempfile("judgment-fetch-")
  dir.create(stage)
  on.exit(unlink(stage, recursive = TRUE), add = TRUE)
  for (i in which(files$File %in% names(source))) {
    name <- basename(files$File[i])
    path <- file.path(stage, name)
    status <- tryCatch(utils::download.file(source[[files$File[i]]], path, mode = "wb",
                                             quiet = TRUE, method = "libcurl"),
                       error = function(e) {message(conditionMessage(e)); 1L})
    if (status != 0L) {
      message(name, " could not be downloaded.")
    } else if (!isTRUE(unname(tools::sha256sum(path)) == files$SHA256[i])) {
      message(name, " differs from the edition. Skipped.")
    } else install_inputs(files[i, ], path)
  }
  result <- check_inputs(chapter)
  if (any(result$Status != "verified"))
    stop("Reference inputs remain missing. See README, Reference inputs.")
  invisible(result)
}
