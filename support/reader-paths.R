# The printed order and the path on disk have different jobs.
book_headings <- function(x) {
  ifelse(grepl("^[0-9]+$", x$printed_chapter),
         paste0(x$printed_chapter, ". ", x$title), x$title)
}

show_contents <- function(prompt = TRUE) {
  x <- utils::read.csv(file.path(project,"chapter-map.csv"), colClasses="character",
                       fileEncoding="UTF-8")
  for (part in unique(x$part)) {
    block <- x[x$part == part, , drop=FALSE]
    cat("\n", part, ". ", block$part_title[1L], "\n", sep="")
    notes <- ifelse(!nzchar(block$results_module), " (reading only)",
                    ifelse(duplicated(block$results_module) |
                             duplicated(block$results_module, fromLast=TRUE), " (shared run)", ""))
    cat(paste0("  ", book_headings(block), notes, "\n"), sep="")
  }
  if (prompt) cat('\nRun source("start.R") and then start_chapter(). Open chapters/README.md for the guides.\n')
}

path_history <- function() {
  file <- file.path(project, "environment", "path-history.tsv")
  if (!file.exists(file)) return(data.frame(prior=character(), current=character()))
  history <- utils::read.delim(file, colClasses="character", na.strings = character())
  safe_names(history$prior)
  if (any(grepl("/", history$prior))) stop("Expected a folder name in the path history.")
  history
}

# Only an upgraded project has this evidence. Fresh downloads never acquire
# old folders. A backed-up script may source its original sibling files.
earlier_editions <- function() {
  if (!dir.exists(update_home)) return(character())
  checked_paths(project, ".judgment-updates")
  candidates <- list.dirs(update_home, recursive=FALSE)
  candidates <- candidates[grepl("^(previous|saved-)", basename(candidates))]
  candidates[file.exists(file.path(candidates, "original", "chapter-map.csv"))]
}

keep_earlier_paths <- function() {
  if (!file.exists(file.path(project, "environment", "path-history.tsv"))) return()
  for (backup in earlier_editions()) {
    checked_paths(project, file.path(".judgment-updates", basename(backup), "original"))
    changes <- utils::read.delim(file.path(backup, "changes.tsv"), colClasses="character")
    old <- path_history()$prior
    keys <- changes$File[is.na(changes$After) & !is.na(changes$Before)]
    keys <- keys[sub("/.*", "", sub("^chapters/", "", keys)) %in% old]
    if (!length(keys)) next
    safe_names(keys)
    from <- checked_paths(file.path(backup, "original"), keys)
    to <- checked_paths(project, keys)
    missing <- !file.exists(to)
    if (!any(missing)) next
    ref <- changes$Before[match(keys[missing], changes$File)]
    if (!identical(hashes(from[missing]), ref)) stop("Check the previous edition backup.")
    for (d in unique(dirname(to[missing]))) dir.create(d, recursive=TRUE, showWarnings=FALSE)
    if (!all(file.copy(from[missing], to[missing], overwrite=FALSE)))
      warning("Unable to restore some earlier script paths. Keep the backup.")
  }
}

# Old exercises can read a CSV directly, without running any R helper first.
# Fill missing files only. Existing old results remain a snapshot of that run.
keep_earlier_outputs <- function(module, destination) {
  if (!length(earlier_editions())) return()
  history <- path_history()
  folders <- history$prior[history$current==module]
  for (folder in folders) {
    # A later change of chapter title preserves the descriptive filenames.
    # Only releases that put programs at the root used the first file aliases.
    prior_layout <- file.exists(file.path(project, "chapters", folder, "run.R"))
    if (!prior_layout && !file.exists(file.path(project, folder, "run.R"))) next
    names <- list.files(destination, recursive=TRUE)
    names <- names[!grepl("^(code/|chapter[.]html$|execution[.]log$)", names)]
    copies <- names
    aliases <- utils::read.delim(file.path(project, "environment", "file-history.tsv"),
                                 colClasses="character")
    if (!prior_layout) for (i in seq_len(nrow(aliases))) {
      hit <- startsWith(basename(names), aliases$current[i])
      if (any(hit)) {
        end <- substring(basename(names[hit]), nchar(aliases$current[i])+1L)
        hit[hit] <- startsWith(end, ".") | startsWith(end, "-static.")
        copies[hit] <- sub(aliases$current[i], aliases$prior[i], names[hit], fixed=TRUE)
      }
    }
    paths <- checked_paths(project, file.path("output", folder, copies))
    missing <- !file.exists(paths)
    for (d in unique(dirname(paths[missing]))) dir.create(d, recursive=TRUE, showWarnings=FALSE)
    if (any(missing) && !all(file.copy(file.path(destination,names[missing]),paths[missing],
                                       overwrite=FALSE)))
      warning("Some files could not be copied to the earlier output folder.")
  }
}
