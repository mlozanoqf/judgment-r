source("renv/activate.R")
if (interactive() && file.exists("chapters/README.md")) {
  source("start.R")
  message("Explore the book with open_judgment().")
  local({
    project <- getwd()
    source("support/reader-paths.R", local = TRUE)
    source("support/updates.R", local = TRUE)
    keep_earlier_paths()
    show_contents()
  })
}
