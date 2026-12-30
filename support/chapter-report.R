# Render the existing files from a chapter run as a local HTML report.
html_text <- function(x) {
  x <- gsub("&", "&amp;", as.character(x), fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  gsub('"', "&quot;", x, fixed = TRUE)
}

file_href <- function(path) {
  vapply(strsplit(path, "/", fixed = TRUE), function(parts) {
    paste(vapply(parts, utils::URLencode, character(1), reserved = TRUE), collapse = "/")
  }, character(1), USE.NAMES = FALSE)
}

html_link <- function(href, label) {
  paste0('<a href="', html_text(href), '">', html_text(label), "</a>")
}

write_report_page <- function(path, title, content) {
  css <- paste(
    "body{font:16px/1.55 system-ui,sans-serif;color:#1e293b;background:#fff;",
    "margin:2rem auto;padding:0 1.25rem;max-width:70rem}",
    "h1,h2{line-height:1.2}a{color:#174a80}nav a{margin-right:1rem}",
    "summary{cursor:pointer;padding:.28rem 0}details{border-bottom:1px solid #dbe3ee}",
    "table{border-collapse:collapse;width:100%;font-variant-numeric:tabular-nums}",
    "td,th{padding:.35rem .55rem;text-align:left;border-bottom:1px solid #dbe3ee}",
    "th{background:#f1f5f9}.scroll{overflow:auto}figure{margin:1rem 0}",
    "figure img{max-width:100%;height:auto;border:1px solid #dbe3ee}",
    "pre{overflow:auto;background:#f6f8fa;padding:1rem;line-height:1.4}",
    "pre span{display:block}pre span:target{background:#fff0b3}",
    "pre a{display:inline-block;min-width:4em;color:#51617a;text-decoration:none}"
  )
  writeLines(enc2utf8(c('<!doctype html><html lang="en"><meta charset="utf-8">',
                        '<meta name="viewport" content="width=device-width, initial-scale=1">',
                        paste0("<title>", html_text(title), "</title><style>", css, "</style>"),
                        paste0("<body><h1>", html_text(title), "</h1>"),
                        content, "</body></html>")), path, useBytes = TRUE)
}

preview_table <- function(x) {
  x <- head(x, 10L)
  cells <- lapply(x, function(column) {
    display <- if (is.list(column)) vapply(column, toString, character(1)) else format(column, trim = TRUE)
    paste0("<td>", html_text(display), "</td>")
  })
  rows <- if (nrow(x)) do.call(paste0, unname(cells)) else character()
  c('<div class="scroll"><table><thead><tr>',
    paste0("<th>", html_text(names(x)), "</th>"), "</tr></thead><tbody>",
    paste0("<tr>", rows, "</tr>")[seq_along(rows)], "</tbody></table></div>")
}

write_chapter_report <- function(project, module, chapters, output, chapter_home = project) {
  metadata <- chapters[chapters$results_module == module, , drop = FALSE]
  headings <- ifelse(!grepl("^[0-9]+$", metadata$printed_chapter), metadata$title,
                     paste0(metadata$printed_chapter, ". ", metadata$title))
  title <- paste(headings, collapse = " / ")
  index <- utils::read.csv(file.path(project, "result-index.csv"),
                           colClasses = "character", fileEncoding = "UTF-8")
  index <- index[index$module == module, , drop = FALSE]

  files <- list.files(output, recursive = TRUE)
  # Each widget ships its own browser dependencies. Link the widget entry point.
  files <- files[!grepl("(^|/)([^/]+_files|lib)(/|$)", files)]
  csv_files <- files[grepl("\\.csv$", files, ignore.case = TRUE)]
  plot_files <- files[grepl("\\.(png|jpe?g|svg|pdf|html)$", files, ignore.case = TRUE)]
  rds_tables <- if ("tables.rds" %in% files) readRDS(file.path(output, "tables.rds"))
  table_keys <- names(rds_tables)
  entries <- setNames(paste0("saved-table-", seq_along(table_keys)), table_keys)
  sources <- c(list.files(file.path(chapter_home, module), pattern = "\\.R$", full.names = FALSE),
               basename(index$file[nzchar(index$file)]))
  sources <- sort(unique(sources))
  source_pages <- setNames(file.path("code", paste0(sources, ".html")), sources)
  dir.create(file.path(output, "code"))
  for (name in sources) {
    relative <- if (identical(chapter_home, project)) file.path(module, name) else
      file.path("chapters", module, name)
    lines <- readLines(file.path(project, relative), warn = FALSE, encoding = "UTF-8")
    anchors <- paste0("L", seq_along(lines))
    numbered <- paste0('<span id="', anchors, '">', html_link(paste0("#", anchors),
                       seq_along(lines)), html_text(lines), "</span>")
    write_report_page(file.path(output, source_pages[[name]]), paste(title, basename(name), sep = " · "),
                      c(html_link("../chapter.html", "Chapter report"),
                        html_link(paste0("../../../", file_href(relative)), "Plain R file"),
                        "<pre><code>", numbered, "</code></pre>"))
  }

  index_rows <- vapply(seq_len(nrow(index)), function(i) {
    item <- index[i, ]
    link <- switch(item$location,
                   "Result code" = html_link(
                     paste0(file_href(source_pages[[basename(item$file)]]), "#L", item$line),
                     item$location),
                   "Chapter code" = html_link(file_href(source_pages[[basename(item$file)]]),
                                              item$location),
                   html_text(item$location))
    aliases <- c(item$label, sub("^tbl-", "", item$label))
    preferred <- if (item$kind == "Figure") plot_files else csv_files
    outputs <- preferred[basename(preferred) %in% item$artifact |
                         tools::file_path_sans_ext(basename(preferred)) %in% aliases]
    entry <- intersect(aliases, table_keys)
    artifact <- ""
    if (length(outputs)) {
      artifact <- html_link(file_href(outputs[1L]), "Output")
    } else if (length(entry)) {
      artifact <- html_link(paste0("#", entries[[entry[1L]]]), "Table preview")
    }
    paste0("<tr><th scope=\"row\">", html_text(paste(item$kind, item$number)),
           "</th><td>", html_text(item$caption), "</td><td>", link, "</td><td>",
           artifact, "</td></tr>")
  }, character(1))
  csv_previews <- lapply(csv_files, function(file) {
    data <- tryCatch(utils::read.csv(file.path(output, file), nrows = 10L,
                                    check.names = FALSE, fileEncoding = "UTF-8"),
                     error = function(e) NULL)
    c(paste0("<details><summary>", html_text(file), "</summary><p>",
             html_link(file_href(file), "Complete CSV"), "</p>"),
      if (length(data)) preview_table(data), "</details>")
  })
  saved_tables <- lapply(table_keys, function(name) {
    entry <- rds_tables[[name]]
    data <- if (is.data.frame(entry)) entry else if (is.list(entry)) entry$data
    if (is.null(data) && is.list(entry)) data <- entry$object
    if (!is.data.frame(data) && !is.matrix(data)) return(NULL)
    c(paste0('<details open id="', entries[[name]], '"><summary>',
             html_text(name), "</summary>"),
      preview_table(as.data.frame(data)), "</details>")
  })
  plots <- lapply(plot_files, function(file) {
    href <- file_href(file)
    if (grepl("\\.(png|jpe?g|svg)$", file, ignore.case = TRUE)) {
      paste0("<figure><a href=\"", href, "\"><img loading=\"lazy\" src=\"", href,
             "\" alt=\"", html_text(file), "\"></a><figcaption>",
             html_link(href, file), "</figcaption></figure>")
    } else {
      paste0("<p>", html_link(href, file), "</p>")
    }
  })
  other_files <- setdiff(files, c(csv_files, plot_files))
  list_links <- function(paths) paste0("<li>", html_link(file_href(paths), paths), "</li>")
  write_report_page(file.path(output, "chapter.html"), title, c(
    "<p>Results from a fresh R session using the companion inputs.</p>",
    '<nav aria-label="Report sections"><a href="#book">Book results</a>',
    '<a href="#tables">Tables</a><a href="#figures">Figures</a><a href="#source">Source files</a>',
    '<a href="#files">Other files</a></nav>',
    '<h2 id="book">Book results</h2>',
    if (length(index_rows)) c(
      "<p>A result code link opens a calculation, plotting block or export at its source line.",
      "A chapter code link opens the complete analysis for a result assembled in the book.",
      "Read book-only pieces in the PDF.</p>",
      '<div class="scroll"><table><thead><tr><th>Number</th><th>Caption</th>',
      "<th>Source</th><th>Generated file</th></tr></thead><tbody>",
      index_rows, "</tbody></table></div>"
    ) else "<p>This module has no numbered tables or figures.</p>",
    '<h2 id="tables">Tables</h2>',
    if (length(csv_previews) || length(saved_tables)) {
      c("<p>Previews show up to ten rows. Open the full CSV or read the saved R objects for complete output.</p>",
        unlist(csv_previews, use.names = FALSE), unlist(saved_tables, use.names = FALSE))
    } else "<p>See Other files for saved results.</p>",
    '<h2 id="figures">Figures</h2>',
    if (length(plots)) unlist(plots, use.names = FALSE) else "<p>No separate figure files.</p>",
    '<h2 id="source">Source files</h2><ul>',
    paste0("<li>", html_link(file_href(source_pages), names(source_pages)), "</li>"),
    "</ul>",
    '<h2 id="files">Other files</h2><ul>', list_links(other_files), "</ul>"
  ))
}
