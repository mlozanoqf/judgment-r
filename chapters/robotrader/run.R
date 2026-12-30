# Run from the project folder, in a fresh R session.
local({
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args)) Sys.setenv(RESULTS_OUTPUT_DIR = args[1])
  source("chapters/robotrader/setup.R", local = TRUE)
  source(file.path(res_module_dir, "analysis.R"), local = TRUE)
  results <- list(prices = prices, stock_raw = stock_raw, model_data = model_data,
    train = train, test = test, fit_rf = fit_rf, fields = fields,
    votes_test = votes_test, pred_test = pred_test, paths = paths,
    tables = tables, plots = plots, tree_trace = tree_trace,
    roc_data = roc_data, auc = auc, buyhold_path = buyhold_path,
    checks = checks, cost_assumptions = cost_assumptions, reference_paths = reference_paths,
    sma_window = sma_window, forest_window = forest_window,
    accounts = accounts, account_data = account_data,
    account_settings = account_settings, signals_list = signals_list,
    reference_accounts = reference_accounts, legacy_paths = legacy_paths,
    legacy_tables = legacy_tables, legacy_buyhold_path = legacy_buyhold_path,
    legacy_plots = legacy_plots, position_records = position_records,
    tree8_data = tree8_data, gini_data = gini_data)
  saveRDS(results, file.path(res_output_dir, "results.rds"), version = 3)
  for (name in names(tables)) {
    write.csv(tables[[name]], file.path(res_output_dir, paste0(name, ".csv")),
              row.names = FALSE)
  }
  write.csv(model_data, file.path(res_output_dir, "features-and-target.csv"), row.names = FALSE)
  write.csv(votes_test, file.path(res_output_dir, "votes-test.csv"), row.names = FALSE)
  for (name in names(paths)) write.csv(paths[[name]],
    file.path(res_output_dir, paste0("daily-", name, ".csv")), row.names = FALSE)
  for (key in names(accounts)) for (view in c("gross", "net")) {
    a <- accounts[[key]][[view]]
    for (object in c("daily", "orders", "lots", "marks"))
      write.csv(a[[object]], file.path(res_output_dir,
        paste(key, view, object, sep = "-")) |> paste0(".csv"), row.names = FALSE)
  }
  saveRDS(list(paths = legacy_paths, tables = legacy_tables,
    buyhold_path = legacy_buyhold_path), file.path(res_output_dir, "historical-haircut-results.rds"))
  for (name in names(position_records)) write.csv(position_records[[name]],
    file.path(res_output_dir, paste0(name, "-completed-positions.csv")), row.names = FALSE)
  for (name in names(plots)) {
    height <- if (name %in% c("wealth_gross_net", "policy_wealth", "sma_hold_wealth",
      "sma_policy_wealth", "forest_policy_wealth", "comparison_net")) 6.6 else
      if (name %in% c("price_context", "return_context")) 5.2 else 4.5
    ggsave(file.path(res_output_dir, paste0(name, ".png")), plots[[name]],
           width = 7, height = height, dpi = 180)
    ggsave(file.path(res_output_dir, paste0(name, ".pdf")), plots[[name]],
           width = 7, height = height, device = grDevices::cairo_pdf)
  }
  jsonlite::write_json(checks, file.path(res_output_dir, "checks.json"),
                       auto_unbox = TRUE, pretty = TRUE, digits = NA)
  capture.output(sessionInfo(), file = file.path(res_output_dir, "session-info.txt"))
  cat("One fitted forest; results written to", normalizePath(res_output_dir), "\n")
  print(tables$four_summary)
})
