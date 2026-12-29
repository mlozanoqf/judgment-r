# One-time bridge. Open the earlier project, then source THIS file from the
# separately extracted new download. All writes stay in the earlier project.
local({
  frames <- vapply(sys.frames(), function(f) if (is.null(f$ofile)) "" else f$ofile, "")
  incoming <- dirname(normalizePath(tail(frames[nzchar(frames)], 1L), winslash = "/"))
  project <- normalizePath(getwd(), winslash = "/")
  if (identical(incoming, project))
    stop("Open your earlier Judgment.Rproj first. Choose upgrade.R from the new download.")
  if (!file.exists(file.path(project, "Judgment.Rproj")))
    stop("Start in the folder containing your earlier Judgment.Rproj.")
  if (file.exists(file.path(project, "environment", "edition.tsv")))
    stop("This project has the updater. Source start.R and use check_for_updates().")
  helper <- file.path(incoming, "support", "updates.R")
  source(helper, local = TRUE)
  ref <- read.delim(file.path(incoming, "support", "previous-files.tsv"), colClasses = "character")
  safe_names(ref$File)
  hashes09 <- setNames(ref$Rev09eeb2f, ref$File)
  hashes43 <- hashes09
  differs <- ref$Rev43cde40 != "same"
  hashes43[differs] <- ref$Rev43cde40[differs]
  candidates <- list("09eeb2f" = hashes09, "43cde40" = hashes43)
  errors <- vapply(candidates, function(x) length(verify_files(project, x)), 0L)
  i <- which.min(errors)
  cat("Earlier project:", project, "\nComparing with", names(candidates)[i], "\n")
  current <- list(version = 0L, files = candidates[[i]])
  plan <- edition_plan(current, incoming)
  if (!length(plan$conflicts) && length(plan$packages))
    source(file.path(project, "start.R"), local = TRUE)
  apply_edition(plan, incoming, helper, confirm = NULL)
})
