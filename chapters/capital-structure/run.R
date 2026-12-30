local({
  args <- commandArgs(trailingOnly = TRUE)
  source("chapters/capital-structure/setup.R", local = TRUE)
  source(file.path(cs_module_dir, "analysis.R"), local = TRUE)
  source(file.path(cs_module_dir, "figures.R"), local = TRUE)
  destination <- if (length(args)) args[[1]] else file.path(dirname(dirname(cs_module_dir)), "output", basename(cs_module_dir))
  dir.create(destination, recursive = TRUE, showWarnings = FALSE)
  destination <- normalizePath(destination, mustWork = TRUE)
  frozen <- normalizePath(cs_data_dir, mustWork = TRUE)
  is_frozen <- function(paths) paths == frozen | startsWith(paths, paste0(frozen, "/"))

  beta_snapshot <- cs_beta_inputs()
  results <- cs_disclosed_numbers(beta_snapshot)
  microsoft_beta <- replay_capital_beta_fit(beta_snapshot$fits$MSFT$full)
  figures <- list(
    walmart_maturities = function() plot_financing_maturities(results$walmart_maturities),
    microsoft_beta_reference = function() {
      plot_financing_beta_reference(microsoft_beta$hc3, microsoft_beta$df)
    },
    candidate_betas = function() plot_financing_betas(results$candidate_betas),
    payment_priority = function() plot_financing_priority(results$follow_on_maturity),
    stress_cash = function() plot_financing_investment(financing_investment())
  )
  outputs <- file.path(destination, c(paste0(names(results), ".csv"),
    paste0(names(figures), ".pdf"), "results.rds", "session-info.txt"))
  existing <- outputs[file.exists(outputs)]
  if (is_frozen(destination) || any(is_frozen(normalizePath(existing, mustWork = TRUE)))) {
    stop("Choose a destination outside the chapter's input data directory.")
  }
  for (name in names(results)) {
    write.csv(results[[name]], file.path(destination, paste0(name, ".csv")), row.names = FALSE)
  }
  for (name in names(figures)) {
    grDevices::pdf(file.path(destination, paste0(name, ".pdf")), width = 6, height = 3.4)
    figures[[name]]()
    dev.off()
  }
  saveRDS(results, file.path(destination, "results.rds"))
  writeLines(capture.output(sessionInfo()), file.path(destination, "session-info.txt"))
  cat("Results written to", destination, "\n")
})
