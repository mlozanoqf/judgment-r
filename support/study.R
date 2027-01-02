# Study copies are plain R scripts. They only use the installed edition and
# the same archived inputs as the report. No code is run by opening a copy.
study_index <- function() {
  read <- function(file, sep) utils::read.table(file.path(project, file), sep = sep,
    header = TRUE, quote = '"', comment.char = "", colClasses = "character",
    na.strings = character(), fileEncoding = "UTF-8", check.names = FALSE)
  index <- read("result-index.csv", ",")
  map <- read("support/study.tsv", "\t")
  extra <- map$kind == "Example"
  if (!identical(index$label, map$label[!extra]))
    stop("The study guide and result index differ. Extract the complete ZIP for this edition.")
  map$number <- map$page <- map$section <- ""
  if ("section" %in% names(index)) map$section[!extra] <- index$section
  map[!extra, c("kind","number","page","caption")] <- index[c("kind","number","page","caption")]
  map$title <- ifelse(extra, map$caption, paste(map$kind, map$number))
  map
}

study_choose <- function(items, title) {
  if (!interactive()) stop("Use a chapter number or a result name in a non-interactive session.")
  cat("\n", title, "\n", sep = "")
  for (j in seq_along(items)) {
    text <- strwrap(items[j], width = max(44L, getOption("width") - 6L))
    cat(sprintf("%3d. ", j), paste(text, collapse = "\n     "), "\n", sep = "")
  }
  repeat {
    answer <- trimws(readline("Choose a number (0 to cancel): "))
    if (!nzchar(answer) || answer == "0") return(0L)
    if (answer %in% as.character(seq_along(items))) return(as.integer(answer))
    message("Choose one of the numbers shown above.")
  }
}

study_heading <- function(row) {
  if (grepl("^[0-9]+$", row$printed_chapter))
    paste("Chapter", row$printed_chapter, "\u00b7", row$title) else row$title
}

study_menu <- function(mode = "all") {
  chapters <- chapter_choices()
  index <- study_index()
  parts <- unique(chapters[c("part", "part_title")])
  repeat {
    i <- study_choose(paste("Part", parts$part, "\u00b7", parts$part_title), "Judgment")
    if (!i) return(invisible(NULL))
    rows <- chapters[chapters$part == parts$part[i], ]
    repeat {
      choices <- vapply(seq_len(nrow(rows)), function(j) study_heading(rows[j, ]), "")
      j <- study_choose(c(choices, "Back"), parts$part_title[i])
      if (!j) return(invisible(NULL))
      if (j > nrow(rows)) break
      row <- rows[j, ]
      chapter <- row$printed_chapter
      if (!nzchar(row$results_module)) {
        open_chapter(chapter)
        next
      }
      if (mode == "chapter") return(open_chapter(chapter))
      all <- index[index$chapter == chapter, ]
      kinds <- intersect(c("Table", "Figure", "Example"), all$kind)
      options <- c(Table = "Open a table", Figure = "Open a figure", Example = "Open another result")
      actions <- if (mode == "all") c("Open entire chapter", options[kinds], "Run entire chapter", "Back") else c(options[kinds], "Back")
      repeat {
        k <- study_choose(actions, choices[j])
        if (!k) return(invisible(NULL))
        action <- actions[[k]]
        if (action == "Back") break
        if (action == "Open entire chapter") return(open_chapter(chapter))
        if (action == "Run entire chapter") return(start_chapter(chapter))
        sub <- all[all$kind == names(options)[match(action, options)], ]
        labels <- ifelse(sub$kind == "Example", sub$title,
                         paste(sub$title, "\u00b7", sub$caption))
        labels[sub$step == "reading"] <- paste0(labels[sub$step == "reading"], " (reading)")
        pick <- study_choose(c(labels, "Back"), action)
        if (!pick) return(invisible(NULL))
        if (pick <= nrow(sub)) {
          result <- open_result(sub$title[pick])
          if (!is.null(result)) return(invisible(result))
        }
      }
    }
  }
}

open_judgment <- function() study_menu()

open_chapter <- function(chapter = NULL) {
  if (is.null(chapter)) return(study_menu("chapter"))
  chapters <- chapter_choices()
  row <- chapters[chapters$printed_chapter == as.character(chapter), ]
  if (nrow(row) != 1L) stop("Choose a chapter from open_chapter().")
  if (!nzchar(row$results_module)) {
    message(row$title, " is a reading chapter.",
            if (nzchar(row$uses)) paste0(" Revisit chapters ", row$uses, " in open_judgment()."))
    return(invisible(NULL))
  }
  study_open(row)
}

open_result <- function(result = NULL) {
  if (is.null(result)) return(study_menu("result"))
  index <- study_index()
  key <- function(s) tolower(trimws(gsub("[[:space:]]+", " ", s)))
  found <- index[key(index$title) == key(result), ]
  if (nrow(found) != 1L) stop("Use a printed name such as Table 5.4 or choose from open_result().")
  if (found$step == "reading") {
    message(found$title, " (p. ", found$page, "): ", found$caption,
            "\nThis item is explained in the book. It has no separate calculation. ",
            "Use open_chapter(", found$chapter, ") for the related work.")
    return(invisible(NULL))
  }
  chapters <- chapter_choices()
  study_open(chapters[chapters$printed_chapter == found$chapter, ], found)
}

study_open <- function(row, result = NULL) {
  text <- study_script(row, result)
  invisible(parse(text = text))
  folder <- file.path(project, "my-work", "exercises")
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  if (!dir.exists(folder)) stop("Choose a writable location for the project.")
  id <- if (is.null(result)) paste0("chapter-", row$printed_chapter) else
    gsub("[^a-z0-9]+", "-", tolower(result$title))
  # Exclusive creation also protects another open session writing a new copy.
  for (version in seq_len(99999L)) {
    path <- file.path(folder, sprintf("%s-%03d.R", id, version))
    if (file.exists(path)) next
    stream <- file(path, open = "wx", encoding = "UTF-8")
    tryCatch(writeLines(text, stream), finally = close(stream))
    message("Your copy: my-work/exercises/", basename(path),
            "\nUse Source to run it. Save changes here and reopen this file to continue.")
    if (interactive() && requireNamespace("rstudioapi", quietly = TRUE) &&
        rstudioapi::isAvailable()) {
      tryCatch(rstudioapi::navigateToFile(path, line = 1, column = 1),
               error = function(e) message("Open the saved copy in the Files pane."))
    } else if (interactive() && (nzchar(Sys.getenv("RSTUDIO")) ||
                                 .Platform$GUI %in% c("AQUA", "Rgui"))) file.edit(path)
    return(invisible(path))
  }
  stop("Choose another folder for some of your previous exercises.")
}

study_header <- function(title) paste0("# ", title, " ----")
study_label <- function(r) {
  if (r$kind == "Example") return(study_header(r$title))
  c(study_header(r$title), paste0("# ", strwrap(r$caption, width = 74)))
}
study_script <- function(row, result = NULL) {
  directory <- file.path("chapters", row$results_module)
  read_code <- function(name) readLines(file.path(project, directory, name), warn = FALSE, encoding = "UTF-8")
  index <- study_index()
  items <- index[index$chapter == row$printed_chapter, ]
  title <- study_heading(row)
  intro <- c(study_header(title), "# Run from Judgment.Rproj. Use Source for the whole exercise or run sections in order.", "")
  lines <- read_code("analysis.R")
  if (!is.null(result) && result$step == "frequency") {
    # Use the same transmutation, summary and layers as the chapter. Make the
    # period a single editable input, including the return column and axes.
    part <- function(key) {
      first <- which(lines == paste("## ----", key, "----"))
      stopifnot(length(first) == 1L)
      last <- min(c(which(startsWith(lines, "## ----") & seq_along(lines) > first), length(lines)+1L))
      lines[(first+1L):(last-1L)]
    }
    calc <- part(items$block[items$step == "frequency" & items$kind == "Table"])
    calc <- calc[2L:(grep("^res_capture", calc)-1L)]
    calc <- sub('period     = "monthly"', 'period     = return_period', calc, fixed = TRUE)
    calc <- gsub("FANG_monthly_returns", "period_returns", calc, fixed = TRUE)
    calc <- gsub("monthly.returns", ".data[[return_column]]", calc, fixed = TRUE)
    out <- c(intro, study_label(result), '# Change "monthly" to "quarterly" and run the file again.',
             'return_period <- "monthly"', 'return_column <- paste0(return_period, ".returns")',
             "", 'suppressPackageStartupMessages(library(tidyquant))', 'library(dplyr)', 'library(ggplot2)',
             "", study_header("Returns from adjusted prices by company"), calc,
             "print(FANG_stats)")
    if (result$kind == "Table") return(out)
    plot <- part(result$block)
    plot <- plot[(grep("^res_plot_observed", plot)+1L):(grep("^\\}\\)", plot)[1L]-1L)]
    plot <- sub('labs(x = "Monthly standard deviation", y = "Mean monthly return")',
                'labs(x = paste(tools::toTitleCase(return_period), "standard deviation"),\n       y = paste("Mean", return_period, "return"))', plot, fixed = TRUE)
    plot <- sub("limits = c(0.01, 0.06)", 'limits = if (return_period == "monthly") c(0.01, 0.06)', plot, fixed = TRUE)
    return(c(out, "", study_header("Mean return against volatility"),
             "chart <-", paste0("  ", plot), "print(chart)"))
  }
  study_chapter_code(intro, directory, read_code, lines, items, result)
}

# A block is a unit of the actual chapter source, including its comments.
# Keep provider calls, order-dependent assignments and random draws together.
study_blocks <- function(lines) {
  head <- grepl("^## ---- .* ----\\s*$", lines)
  markers <- sub("^## ---- (.*) ----\\s*$", "\\1", lines[head])
  keys <- c("begin", markers)
  if (anyDuplicated(keys)) stop("Repeated source block. Check the installed edition.")
  split(lines[!head], factor(keys[cumsum(head)[!head] + 1L], levels = keys))
}

# Include the text of the functions actually called by a model or drawing, even
# when setup also provides them. Work from their original source, not deparse().
study_functions <- function(lines, calls) {
  expr <- parse(text = lines, keep.source = TRUE)
  definitions <- vapply(expr, function(x) {
    if (is.call(x) && identical(x[[1L]], as.name("<-")) && is.symbol(x[[2L]]) &&
        is.call(x[[3L]]) && identical(x[[3L]][[1L]], as.name("function")))
      as.character(x[[2L]]) else ""
  }, "")
  needed <- unique(all.names(parse(text = calls)))
  repeat {
    include <- nzchar(definitions) & definitions %in% needed
    more <- setdiff(all.names(expr[include]), needed)
    if (!length(more)) break
    needed <- c(needed, more)
  }
  unlist(lapply(attr(expr, "srcref")[include], function(ref)
    c(lines[ref[1L]:ref[3L]], "")), use.names = FALSE)
}

study_chapter_code <- function(intro, directory, read_code, lines, items, result) {
  blocks <- study_blocks(lines)
  # The first factor-model chapter needs the CAPM illustration but not
  # the second chapter's GMM fits. Both still use the same factor inputs.
  if ("tbl-asset-capm-corners" %in% items$label) {
    first <- match("asset-cross-sectional-beta-method", names(blocks))
    stopifnot(!is.na(first))
    blocks <- blocks[c(names(blocks)[seq_len(first - 1L)], "asset-cochrane-capm-example")]
  }
  # Archived golden values are checks for the report, not constraints on
  # a student's choice of sample, signal or forest settings.
  if ("robot-check-reference" %in% names(blocks)) {
    blocks[["robot-check-reference"]] <- character()
    blocks[["robot-final-checks"]] <- character()
  }
  snippets <- study_blocks(readLines(file.path(project, "support", "study-snippets.R"),
                                     warn = FALSE, encoding = "UTF-8"))
  folder <- file.path(project, directory)
  has <- function(name) file.exists(file.path(folder, name))
  work <- if (is.null(result)) items[items$step != "reading", ] else result
  # The sources implement some independent applications at the end of a file.
  # Keep those separate when the book discusses the application first.
  wrapped <- names(blocks)[vapply(blocks, function(s) any(startsWith(s, "res_plot_begin(")), logical(1))]
  separate <- unique(c(wrapped, items$block[items$step == "draw"],
                       grep("-(modern|spx-market|spx-hedge|surface-reference)$", names(blocks), value = TRUE)))
  separate <- setdiff(separate, c("begin", "end"))
  blocks$end <- character()
  # A plot block can create a series used in a later table. Extract its
  # assignments, loops and RNG setup when only the later result is requested.
  # For example, the ten-stock optimizer replaces the earlier four-stock fit.
  if (!is.null(result)) {
    # Unwrapped base graphics can also load data (e.g. exchange rates).
    drawings <- union(wrapped, items$block[items$step == "draw"])
    for (id in setdiff(drawings, result$block)) {
      blocks[[id]] <- study_plot_inputs(blocks[[id]])
    }
    separate <- setdiff(separate, drawings)
  }
  if (has("beta.R")) {
    blocks$end <- c("beta_snapshot <- cs_beta_inputs()",
                    "results <- cs_disclosed_numbers(beta_snapshot)",
                    "microsoft_beta <- replay_capital_beta_fit(beta_snapshot$fits$MSFT$full)")
  } else if (!has("setup.R")) {
    blocks$end <- "results <- financial_management_results()"
  }
  selected <- function(r) {
    if (r$step == "independent") return(character())
    stopifnot(r$block %in% names(blocks))
    if (r$block %in% c("heat-diffusion", "metal-computer", "particle-cloud",
                        "price-exposure", "four-profiles", "electron-interference") ||
        grepl("-(modern|spx-hedge|spx-market|hull-replica|hull-parity|hull-crr|hull-american|heat-grid|heat-map|rod-readings|split-pricing|common-volatility)$", r$block))
      return(r$block)
    if (endsWith(r$block, "-spx-smile")) return(c(sub("smile$", "market", r$block), r$block))
    prefix <- names(blocks)[seq_len(match(r$block, names(blocks)))]
    # Other drawings can be prerequisites (axis vectors, simulation samples).
    # Keep their computations but do not start any report graphics devices.
    prefix <- setdiff(prefix, setdiff(separate, r$block))
    if (is.null(result)) return(prefix)
    # A standalone ARIMA refit needs the pretest observations, not a
    # re-selection of the supervised models or multi-origin ensemble.
    if ("ml-arima-series" %in% prefix && !"ml-average-forecast" %in% prefix) {
      return(c(prefix[seq_len(match("ml-sample-split", prefix))], "ml-final-models",
               prefix[match("ml-arima-series", prefix):length(prefix)]))
    }
    if (identical(r$block, "vf-policy-comparison")) return(c("vf-states", r$block))
    # Independently seeded comparisons do not need an earlier optimization.
    from <- function(key) prefix[seq.int(match(key, prefix), length(prefix))]
    if (any(endsWith(prefix, "-block-51")) && "fang-random-search" %in% wrapped)
      return(from(grep("-block-51$", prefix, value = TRUE)))
    if (any(endsWith(prefix, "-block-31")) && "fang-random-search" %in% wrapped &&
        !any(endsWith(prefix, "-block-39")))
      return(from(grep("-block-31$", prefix, value = TRUE)))
    prefix
  }
  groups <- lapply(seq_len(nrow(work)), function(i) selected(work[i, ]))
  needed <- unique(unlist(groups))
  if (is.null(result)) needed <- unique(c(needed, setdiff(names(blocks), separate)))
  if (has("setup.R") && length(needed)) {
    setup <- sprintf('suppressPackageStartupMessages(source("%s/setup.R", local = TRUE))', directory)
    intro <- c(intro, study_header("Packages and archived inputs"), setup, "")
  }
  if ("tbl-asset-beta-prices" %in% items$label)
    intro <- c(intro, "# First estimate exposures from the monthly data. The cross-section uses those estimates.", "")
  if (!is.null(result) && any(c("ml-historical-validation","fpp3-nnar-fit","fang-random-search",
                              "asset-sdf-gmm-ff3-second-stage","ten-stock-random-search") %in% needed)) {
    message("This exercise refits earlier models or simulations. Allow time for the calculations.")
    intro <- c(intro, "# This exercise refits earlier models or simulations. It may take several minutes.", "")
  }
  if (any(work$step == "shared"))
    intro <- c(intro, "# These results share one calculation. Run it once before comparing the outputs.", "")
  # Report-only devices and table formatting do not belong in the editor.
  # Captures bind the original expression to a name instead of exporting files.
  emitted <- character()
  capture_name <- function(key) {
    n <- match(key, items$display)
    if (is.na(n)) return("invisible")
    tolower(gsub("[^a-zA-Z0-9]", "_", items$title[n]))
  }
  clean <- function(id) {
    s <- blocks[[id]]
    if (identical(id, "ml-final-models") && !"ml-historical-validation" %in% needed) {
      split <- match(TRUE, startsWith(s, "test_calendar <-"))
      stopifnot(!is.na(split), any(startsWith(s, "train_valid_tbl <-")))
      s <- s[seq_len(split - 1L)]
    }
    if (!length(s)) return(character())
    s <- s[!grepl("^res_current_block <-|^res_plot_begin\\(|^(invisible\\()?res_plot_end\\(|^res_plot_display <-|^ +res_plot_value[)]$|^if\\(inherits\\(res_plot_value", s)]
    # kable() in the option ledger writes a report record. The student
    # reads the same data frame immediately below the calculation instead.
    if (any(startsWith(s, "kable("))) {
      expr <- parse(text = s, keep.source = TRUE)
      omit <- vapply(expr, function(call)
        is.call(call) && identical(call[[1L]], as.name("kable")), logical(1))
      s <- s[-unlist(lapply(attr(expr, "srcref")[omit], function(ref) ref[1L]:ref[3L]))]
    }
    if (any(grepl("^res_plot_value <-", s))) {
      s <- sub("^res_plot_observed <- withVisible\\(", "chart <- (", s)
      s <- sub("^res_plot_value <-.*", 'if (inherits(chart, c("ggplot", "htmlwidget", "trellis"))) print(chart)', s)
    }
    for (j in grep('^res_capture\\("', s)) {
      key <- sub('^res_capture\\("([^"]+)".*', "\\1", s[j])
      s[j] <- sub('^res_capture\\("[^"]+",\\s*', paste0(capture_name(key), " <- ("), s[j])
    }
    for (file in c("four-policies.R","position-diagnostics.R","modern.R")) {
      loc <- which(startsWith(s, "source(") & grepl(paste0('"', file, '"'), s, fixed = TRUE))
      if (length(loc)) {
        source <- read_code(file)
        if (file == "four-policies.R") {
          parts <- study_blocks(source)
          parts[["robot-account-checks"]] <- "signals_list <- list(SMA11 = sma_position, Forest = forest_position)"
          source <- unlist(parts, use.names = FALSE)
        }
        s <- append(s[-loc], source, after = loc-1L)
      }
    }
    s <- sub("^invisible <- [(]", "invisible(", s)
    if (id == "begin") s <- s[!grepl("^# Complete Chapter|^# after setup", s)]
    if (!length(s)) return(character())
    c(s, "")
  }
  emit <- function(ids) {
    fresh <- setdiff(ids, emitted)
    emitted <<- union(emitted, fresh)
    unlist(lapply(fresh, clean), use.names = FALSE)
  }
  body <- character()
  section <- ""
  for (i in seq_len(nrow(work))) {
    r <- work[i, ]
    if (nzchar(r$section) && !identical(r$section, section)) {
      section <- r$section
      body <- c(body, study_header(section), "")
    }
    block <- emit(groups[[i]])
    expr <- r$display
    if (r$step == "capture") expr <- capture_name(expr)
    if (r$step == "last") {
      block <- sub("^FANG \\|>", "monthly_prices <- FANG |>", block)
      expr <- "monthly_prices"
    }
    if (r$step == "frequency" && r$kind == "Figure") expr <- ""
    if (nzchar(r$extra)) block <- c(block, snippets[[r$extra]], "")
    if (nzchar(expr)) {
      show <- if (r$kind == "Figure" && grepl("^[[:alpha:]_]+\\(", expr))
        expr else paste0("print(", expr, ")")
      block <- c(block, show)
    }
    if (!is.null(result) && "vf-revised-offer" %in% names(blocks)) {
      block <- study_cash_dependencies(block)
    }
    body <- c(body, study_label(r), block, "")
  }
  if (is.null(result)) {
    rest <- emit(needed)
    if (length(rest) && any(nzchar(rest)))
      body <- c(body, study_header("Additional calculations and consistency checks"), rest)
  }
  helpers <- character()
  for (file in c("figures.R", "beta.R", "model.R", "buyer.R", "accounting.R",
                 "presentation-helpers.R", "helpers.R", "historical.R", "indicators.R",
                 "spx-hedges.R", "spx-sample.R", "cochrane-bridges.R", "setup.R")) {
    if (has(file) && (file != "figures.R" || any(work$kind == "Figure")))
      helpers <- c(helpers, study_functions(read_code(file), c(body, helpers)))
  }
  if (length(helpers)) intro <- c(intro, study_header("Functions used in the calculation"), helpers)
  c(intro, body)
}

study_plot_inputs <- function(lines) {
  begin <- which(startsWith(lines, "res_plot_begin("))
  body <- character()
  inner <- lines
  if (length(begin)) {
    body <- lines[seq_len(begin - 1L)]
    start <- grep("^res_plot_observed <- withVisible", lines)
    end <- grep("^res_plot_value <-", lines)
    if (!length(start) || !length(end)) return(body)
    inner <- lines[(start + 1L):(end - 2L)]
  }
  expr <- parse(text = inner, keep.source = TRUE)
  for (i in seq_along(expr)) {
    part <- expr[[i]]
    if (!is.call(part) || !is.symbol(part[[1L]]) ||
        !as.character(part[[1L]]) %in% c("<-", "=", "for", "set.seed", "data")) next
    if ("persp" %in% all.names(part)) next
    ref <- attr(expr, "srcref")[[i]]
    body <- c(body, inner[ref[1L]:ref[3L]])
  }
  body
}

# The dated cash-flow examples are deterministic, with ordinary assignments
# and balance recurrences. Walk backwards from the requested display to avoid
# giving a borrower every preceding savings and loan exercise. Do not apply
# this reduction to simulations, stateful fits or sequential provider calls.
study_cash_dependencies <- function(lines) {
  expr <- parse(text = lines, keep.source = TRUE)
  keep <- logical(length(expr))
  need <- character()
  for (i in rev(seq_along(expr))) {
    x <- expr[[i]]
    writes <- character()
    if (is.call(x) && is.symbol(x[[1L]])) {
      op <- as.character(x[[1L]])
      if (op %in% c("<-", "=")) {
        target <- x[[2L]]
        while (is.call(target)) target <- target[[2L]]
        writes <- as.character(target)
      }
      # The only top-level loop fills the savings schedule, carrying a
      # balance forward. Its local interest variable is also a loan field.
      if (op == "for") {
        stopifnot(identical(x[[3L]], quote(saving_schedule$year)))
        writes <- c("saving_schedule", "saving_balance")
      }
    }
    if (i == length(expr) || any(writes %in% need)) {
      keep[i] <- TRUE
      need <- union(need, all.names(x))
      # all.names() skips the pairlist of default function arguments.
      if (is.call(x) && identical(x[[1L]], as.name("<-")) && is.call(x[[3L]]) &&
          identical(x[[3L]][[1L]], as.name("function"))) {
        defaults <- as.list(x[[3L]][[2L]])
        need <- union(need, unlist(lapply(defaults, all.names)))
      }
    }
  }
  unlist(lapply(attr(expr, "srcref")[keep], function(ref)
    lines[ref[1L]:ref[3L]]), use.names = FALSE)
}
