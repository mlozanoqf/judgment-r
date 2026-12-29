# Only the separate code download needs this step. Never replace edited data.
book_inputs <- function() {
  read.delim(file.path(project, "environment", "book-inputs.tsv"), colClasses = "character")
}

import_book_inputs <- function(archive = file.choose()) {
  inputs <- book_inputs()
  if (any(grepl("(^/|:|\\\\|(^|/)\\.\\.(/|$))", inputs$File)))
    stop("Invalid reference file name.")
  target <- file.path(project, inputs$File)
  todo <- !file.exists(target)
  if (any(!todo) &&
      !isTRUE(all(tools::sha256sum(target[!todo]) == inputs$SHA256[!todo])))
    stop("An existing input differs from the reference. Use a separate, fresh project copy.")
  if (!any(todo)) {
    message("All book inputs are present and verified.")
    return(invisible(target))
  }
  items <- paste0("companion-r/", inputs$File[todo])
  index <- utils::unzip(archive, list = TRUE)$Name
  if (anyDuplicated(index) || !all(items %in% index))
    stop("Choose the complete emf-results-code.zip supplied with the book.")
  stage <- tempfile("judgment-inputs-")
  dir.create(stage)
  on.exit(unlink(stage, recursive = TRUE), add = TRUE)
  utils::unzip(archive, files = items, exdir = stage)
  from <- file.path(stage, items)
  if (!isTRUE(all(tools::sha256sum(from) == inputs$SHA256[todo])))
    stop("These inputs come from a different edition. No files were installed.")
  for (folder in unique(dirname(target[todo]))) {
    if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE))
      stop("Cannot create the input directory: ", folder)
  }
  if (!all(file.copy(from, target[todo], overwrite = FALSE)))
    stop("Could not install all the inputs. Check write access and retry.")
  message("Installed ", sum(todo), " verified book inputs.")
  invisible(target)
}
