# Loaded in start.R's private environment. Only explicit requests use the network.
edition_file <- "environment/edition.tsv"
update_home <- file.path(project, ".judgment-updates")
update_url <- "https://codeload.github.com/mlozanoqf/judgment-r/zip/refs/heads/main"

make_work_folders <- function() {
  for (name in c("exercises", "assignments", "projects", "data", "results")) {
    path <- checked_paths(project, file.path("my-work", name))
    if (!dir.exists(path) && !dir.create(path, recursive = TRUE, showWarnings = FALSE))
      warning("Could not create ", path, ". Save your work in a writable folder.")
  }
}

# Restrict both ZIP extraction and the list of destinations in the project.
safe_names <- function(paths) {
  lower <- tolower(paths)
  invalid <- !grepl("^[a-z0-9_.-]+(/[a-z0-9_.-]+)*$", lower) |
    grepl("(^|/)([.][.]?|[.]git|my-work|output|[.]judgment-updates|[.]rproj[.]user)(/|$)", lower) |
    grepl("[.](/|$)", lower) |
    (startsWith(lower, "renv/") & !lower %in%
       c("renv/activate.r", "renv/.gitignore", "renv/license", "renv/settings.json"))
  if (anyNA(paths) || any(invalid) || anyDuplicated(lower))
    stop("Invalid, reserved or duplicate file name in the update.")
}

# Check intermediate directories too. A link must never redirect a write.
checked_paths <- function(root, paths) {
  if (anyNA(paths) || any(grepl("(^/|:|\\\\|(^|/)[.][.]?(/|$))", paths)))
    stop("Expected a relative path inside the project.")
  parts <- paths
  parents <- unique(dirname(paths))
  while (length(parents <- setdiff(parents, "."))) {
    parts <- c(parts, parents)
    parents <- unique(dirname(parents))
  }
  links <- Sys.readlink(file.path(root, parts))
  if (any(!is.na(links) & nzchar(links))) stop("A managed path is a link. Nothing overwritten.")
  file.path(root, paths)
}

hashes <- function(paths) unname(tools::sha256sum(paths))

read_edition <- function(root) {
  path <- checked_paths(root, edition_file)
  if (!file.exists(path)) stop("Missing edition inventory. See the README for earlier downloads.")
  header <- readLines(path, n = 1L, warn = FALSE)
  if (length(header) != 1L || !grepl("^Edition [1-9][0-9]{0,8}$", header))
    stop("Unknown edition format.")
  files <- read.delim(path, skip = 1L, colClasses = "character", quote = "")
  required <- c("start.R", "Judgment.Rproj", "renv.lock", "environment/book-inputs.tsv",
                "support/updates.R", "chapter-map.csv", "result-index.csv", "README.md")
  if (!identical(names(files), c("File", "SHA256")) || !all(required %in% files$File) ||
      !all(grepl("^[0-9a-f]{64}$", files$SHA256))) stop("Incomplete edition inventory.")
  paths <- c(files$File, edition_file)
  safe_names(paths)
  list(version = as.integer(sub("Edition ", "", header)),
       files = setNames(c(files$SHA256, hashes(path)), paths))
}

verify_files <- function(root, files) {
  paths <- checked_paths(root, names(files))
  found <- file.exists(paths) & !dir.exists(paths)
  ok <- rep(FALSE, length(paths))
  ok[found] <- hashes(paths[found]) == files[found]
  names(files)[is.na(ok) | !ok]
}

# A locally supplied ZIP must come from the official reader repository.
unpack_release <- function(archive, temp) {
  if (is.null(archive)) {
    archive <- file.path(temp, "reader.zip")
    status <- utils::download.file(update_url, archive, method = "libcurl",
                                   mode = "wb", quiet = TRUE)
    if (status != 0L) stop("Download failed. Keep your existing copy and retry later.")
  }
  items <- utils::unzip(archive, list = TRUE)
  members <- items$Name[!endsWith(items$Name, "/")]
  roots <- unique(sub("/.*", "", members))
  if (length(roots) != 1L || !grepl("^judgment-r(-[A-Za-z0-9._-]+)?$", roots) ||
      !all(grepl("/", members, fixed = TRUE))) stop("Choose the Judgment R project ZIP.")
  paths <- sub("^[^/]+/", "", members)
  safe_names(paths)
  if (!edition_file %in% paths) stop("This ZIP predates the updater. Keep it as a separate copy.")
  utils::unzip(archive, files = members, exdir = temp, unzip = "internal")
  root <- file.path(temp, roots)
  if (!setequal(paths, names(read_edition(root)$files))) stop("ZIP inventory mismatch.")
  root
}

edition_plan <- function(current, next_root) {
  target <- read_edition(next_root)
  old <- current$files
  new <- target$files
  if (length(verify_files(next_root, new))) stop("Damaged download. No project files changed.")
  if (target$version < current$version ||
      (target$version == current$version && !identical(old, new)))
    stop("This copy is older or conflicts with the installed edition. Keep it separate.")
  paths <- union(names(old), names(new))
  safe_names(paths)
  a <- unname(old[paths])
  b <- unname(new[paths])
  change <- is.na(a) | is.na(b) | a != b
  edits <- data.frame(File = paths, Before = a, After = b)[change, , drop = FALSE]
  added <- setdiff(names(new), names(old))
  collisions <- added[file.exists(checked_paths(project, added))]
  # RStudio can add a local ProjectId on first open. Keep those preferences
  # if the publisher has made no change to the project file.
  preferences <- "Judgment.Rproj"
  local_settings <- checked_paths(project, preferences)
  if (identical(old[preferences], new[preferences]) && file.exists(local_settings) &&
      !dir.exists(local_settings)) {
    old <- old[names(old) != preferences]
    new <- new[names(new) != preferences]
  }
  conflicts <- c(verify_files(project, old), collisions)

  chapters <- read.csv(file.path(next_root, "chapter-map.csv"), colClasses = "character")
  modules <- sub("/.*", "", sub("^chapters/", "", edits$File))
  ids <- chapters$printed_chapter[chapters$results_module %in% modules]
  inputs <- read.delim(file.path(next_root, "environment/book-inputs.tsv"), colClasses = "character")
  if (anyDuplicated(inputs$File) || !identical(unname(new[inputs$File]), inputs$SHA256))
    stop("The reference inputs disagree with the edition inventory.")
  inputs <- inputs[inputs$File %in% edits$File, , drop = FALSE]
  ids <- unique(c(ids, unlist(strsplit(inputs$Chapter, "/", fixed = TRUE))))
  deps <- function(root) {
    path <- list.files(file.path(root, "environment"), "^packages-.*[.]tsv$", full.names = TRUE)
    if (length(path) != 1L) stop("Expected a single package inventory.")
    d <- read.delim(path, colClasses = "character")
    list(r = sub("^packages-(.*)[.]tsv$", "\\1", basename(path)),
         versions = setNames(d$Version, d$Package))
  }
  before <- deps(project)
  after <- deps(next_root)
  packages <- names(after$versions)[which(is.na(before$versions[names(after$versions)]) |
    before$versions[names(after$versions)] != after$versions)]
  cat("Installed reader edition:", current$version, "  Available:", target$version, "\n")
  if (!nrow(edits)) {
    if (!length(conflicts)) cat("This copy is up to date.\n")
  } else {
    cat("Changed book files:", nrow(edits), "\n")
    if (length(ids)) {
      changed <- chapters[chapters$printed_chapter %in% ids, , drop = FALSE]
      titles <- ifelse(grepl("^[0-9]+$", changed$printed_chapter),
                       paste0(changed$printed_chapter, ". ", changed$title), changed$title)
      cat("Chapters with changed files or inputs:\n", paste(titles, collapse = "\n"), "\n", sep = "")
    }
    cat("New or revised reference inputs:", nrow(inputs), "\n")
    cat("New or changed package requirements:", length(packages), "\n")
    if (length(packages)) cat(paste(packages, collapse = ", "), "\n")
    if (before$r != after$r) cat("This edition requires R", after$r, "in a separate project.\n")
  }
  if (length(conflicts))
    cat("Local changes, missing files or name conflicts:\n", paste(conflicts, collapse = "\n "), "\n",
        "Preserve your changes in my-work and restore the original files before updating.\n")
  list(installed = current$version, available = target$version, changes = edits,
       chapters = ids, inputs = inputs$File, packages = packages, conflicts = conflicts,
       required_r = after$r, target = new)
}

approved <- function(confirm, question) {
  if (is.null(confirm) && interactive()) confirm <- utils::askYesNo(question, default = FALSE)
  if (isTRUE(confirm)) return(TRUE)
  message("Cancelled. Your copy is unchanged.")
  FALSE
}

# A backup contains only previously managed files that will change. The same
# recovery procedure handles errors, an interrupted R session and an explicit undo.
recover_files <- function(folder) {
  edits <- read.delim(file.path(folder, "changes.tsv"), colClasses = "character", quote = "")
  safe_names(edits$File)
  dest <- checked_paths(project, edits$File)
  saved <- checked_paths(file.path(folder, "original"), edits$File)
  present <- file.exists(dest)
  actual <- rep(NA_character_, nrow(edits))
  actual[present] <- hashes(dest[present])
  different <- present & (is.na(actual) |
    ((is.na(edits$Before) | actual != edits$Before) & (is.na(edits$After) | actual != edits$After)))
  if (any(different)) stop("Save these later edits separately before recovery: ",
                           paste(edits$File[different], collapse = ", "))
  needed <- !is.na(edits$Before)
  if (!all(file.exists(saved[needed])) || !identical(hashes(saved[needed]), edits$Before[needed]))
    stop("The backup is incomplete. No files restored.")
  for (i in rev(seq_len(nrow(edits)))) {
    if (identical(actual[i], edits$Before[i])) next
    if (present[i] && !file.remove(dest[i])) stop("Close open files and retry recovery.")
    if (needed[i] && !file.copy(saved[i], dest[i])) stop("Could not recover ", edits$File[i])
  }
  if (!identical(hashes(dest[needed]), edits$Before[needed]) || any(file.exists(dest[!needed])))
    stop("Recovery check failed. Keep the backup.")
  if (!file.rename(folder, tempfile("restored-", update_home))) stop("Could not archive the backup.")
  message("Previous book files restored. Reopen Judgment.Rproj and run check_setup() after sourcing start.R.")
  invisible(TRUE)
}

apply_edition <- function(plan, source_root, helpers, confirm) {
  if (length(plan$conflicts)) stop("Update stopped before replacing any file.")
  if (!nrow(plan$changes)) return(invisible(FALSE))
  if (file.exists(file.path(project, ".git"))) stop("Use a separate extracted ZIP for updates.")
  if (as.character(getRversion()) != plan$required_r)
    stop("Use R ", plan$required_r, " in a separate copy. Your project is unchanged.")
  checked_paths(project, ".judgment-updates")
  if (dir.exists(file.path(update_home, "pending"))) stop("Recover the interrupted update first.")
  if (!approved(confirm, "Apply this edition here and keep a backup?")) return(invisible(FALSE))
  if (length(list.files(file.path(project, "output"), pattern = "[.]lock$", all.files = TRUE)))
    stop("Wait for chapter runs to finish before updating.")
  if (!dir.exists(update_home) && !dir.create(update_home)) stop("Cannot create the backup folder.")
  pending <- file.path(update_home, "pending")
  previous <- file.path(update_home, "previous")
  if (!dir.create(pending, showWarnings = FALSE)) stop("Another update is in progress.")
  prepared <- committed <- FALSE
  on.exit({
    if (!prepared) unlink(pending, recursive = TRUE)
    else if (!committed) recover_files(pending)
  }, add = TRUE)
  edits <- plan$changes
  old <- !is.na(edits$Before)
  next_files <- !is.na(edits$After)
  original <- file.path(pending, "original")
  paths <- checked_paths(project, edits$File)
  backup <- file.path(original, edits$File)
  for (dir in unique(dirname(backup))) dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  if (!all(file.copy(paths[old], backup[old])) || !identical(hashes(backup[old]), edits$Before[old]))
    stop("Could not make a verified backup.")
  write.table(edits, file.path(pending, "changes.tsv"), sep = "\t", row.names = FALSE, quote = FALSE)
  if (!file.copy(helpers, file.path(pending, "updates.R"))) stop("Cannot save the recovery code.")
  writeLines(c('local({', '  project <- getwd()',
               '  source(".judgment-updates/pending/updates.R", local = TRUE)',
               '  recover_files(file.path(update_home, "pending"))', '})'),
             file.path(pending, "recover.R"))
  # Finish all copying before touching any originals. Renames below stay
  # on the same filesystem, even when the download used a different disk.
  incoming <- file.path(pending, "incoming")
  dir.create(incoming)
  staged <- file.path(incoming, as.character(seq_len(nrow(edits))))
  if (!all(file.copy(file.path(source_root, edits$File[next_files]), staged[next_files])) ||
      !identical(hashes(staged[next_files]), edits$After[next_files]))
    stop("Cannot prepare all replacement files. Check free space and try again.")
  prepared <- TRUE
  for (i in seq_len(nrow(edits))) {
    if (old[i] && (!identical(hashes(paths[i]), edits$Before[i]) || !file.remove(paths[i])))
      stop("Could not replace ", edits$File[i])
    if (next_files[i]) {
      dir.create(dirname(paths[i]), recursive = TRUE, showWarnings = FALSE)
      if (file.exists(paths[i]) || !file.rename(staged[i], paths[i]))
        stop("Cannot install ", edits$File[i])
    }
  }
  if (length(verify_files(project, plan$target)) || any(file.exists(paths[!next_files])))
    stop("Verification failed. Restoring previous files.")
  if (length(plan$packages)) {
    message("Checking the project library against the updated requirements.")
    restore_packages()
  }
  if (dir.exists(previous) && !file.rename(previous, tempfile("saved-", update_home)))
    stop("Cannot retain the previous backup.")
  if (!file.rename(pending, previous)) stop("Cannot finish the update.")
  committed <- TRUE
  make_work_folders()
  message("Updated. Reopen Judgment.Rproj, source start.R and rerun the chapter you need.",
          "\nYour work and existing reports are still in place. Reports describe the last run.")
  invisible(TRUE)
}

reader_update <- function(install, archive, confirm = NULL) {
  temp <- tempfile("judgment-")
  if (!dir.create(temp)) stop("Cannot create a temporary folder.")
  on.exit(unlink(temp, recursive = TRUE), add = TRUE)
  target <- unpack_release(archive, temp)
  plan <- edition_plan(read_edition(project), target)
  if (!install) return(invisible(plan))
  apply_edition(plan, target, file.path(project, "support", "updates.R"), confirm)
}

check_for_updates <- function(archive = NULL) reader_update(FALSE, archive)
update_judgment <- function(archive = NULL, confirm = NULL) reader_update(TRUE, archive, confirm)

undo_judgment_update <- function(confirm = NULL) {
  checked_paths(project, ".judgment-updates/previous")
  previous <- file.path(update_home, "previous")
  if (dir.exists(file.path(update_home, "pending"))) stop("Recover the interrupted update first.")
  if (!dir.exists(previous)) stop("No previous update to undo.")
  if (!approved(confirm, "Restore the previous book files?")) return(invisible(FALSE))
  recover_files(previous)
}
