collect_asset_results <- function(envir) {
objects <- c("sample_end", "download_date", "ff_source_manifest", "fund_source_manifest",
 "ff3", "momentum", "ff5", "portfolios_25", "ff3_momentum", "all_factors",
 "factor_windows", "data_version_controls", "factor_perf", "ff5_perf", "all_factor_perf",
 "fund_prices", "fund_returns", "fund_factors", "portfolio_long", "portfolio_label_tbl",
 "portfolio_factor_data", "portfolio_all_factor_data", "portfolio_ff5_factor_data", "model_sample_controls", "fund_factor_returns",
 "fund_factor_perf", "portfolio_perf", "portfolio_means", "portfolio_surface_data",
 "fund_capm_tidy", "fund_capm_aug", "portfolio_residual_tests", "fund_residual_tests", "fund_residual_acf", "fund_acf_band",
 "portfolio_capm_diagnostics", "ff3_betas", "ff3_expected", "ff3_time_series_fit", "ff4_time_series_fit",
 "ff3_ts_limits", "ff4_ts_limits", "model_comparison_roadmap", "beta_wide", "cross_section_data",
 "cross_section_aug", "sdf_ff3_first_stage", "sdf_ff3_second_stage", "sdf_data", "sdf_aug",
 "sdf_ff3_j_tests", "sdf_ff4_first_stage", "sdf_ff4_second_stage", "sdf_ff4_j_tests",
 "sdf_ff5_first_stage", "sdf_ff5_second_stage", "sdf_ff5_j_tests", "sdf_gmm_model_tests",
 "result_controls", "sdf_gmm_coefficients", "comparison_methods", "method_error_summary", "method_limits",
 "portfolio_order", "pricing_error_long", "largest_pricing_errors", "largest_by_method",
 "beta_comparison", "capm_corner_example", "beta_prices", "beta_fit_summary",
 "beta_contributions", "beta_selected", "alpha_hac", "beta_precision",
 "sdf_bridge_first", "sdf_bridge_second", "sdf_bridge_table", "weighting_example", "weighting_stage_comparison",
 "momentum_increment", "hml_residualization", "sdf_ff4_discount_factors",
 "factor_history", "factor_pairs", "factor_episodes", "similar_market_betas",
 "ff_market_control", "ff_window_comparison", "ff_window_corners", "industry_source",
 "industry_betas", "transfer_coefficients", "size_transfer_errors",
 "industry_transfer_errors", "industry_transfer_table",
 "ff3_return_errors", "ff3_return_summary", "ff3_small_spread",
 "ff3_error_concentration")
missing <- objects[!vapply(objects, exists, logical(1), envir = envir, inherits = FALSE)]
stopifnot(!length(missing))
results <- mget(objects, envir = envir)
results$model_audits <- lapply(mget(c("fund_capm", "portfolio_capm", "portfolio_ff3", "portfolio_ff4"), envir = envir), function(x) list(tidy = tidy_factor_model(x), glance = glance_factor_model(x), augmented = augment_factor_model(x)))
results$cross_section_model_audit <- list(tidy = broom::tidy(get("cross_section_fit", envir = envir)), glance = broom::glance(get("cross_section_fit", envir = envir)), covariance = vcov(get("cross_section_fit", envir = envir)))

  results
}

save_asset_results <- function(envir, output_dir, figures = TRUE) {
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  results <- collect_asset_results(envir)
  saveRDS(results, file.path(output_dir, "results.rds"), version = 3)
  tables <- get("asset_tables", envir = envir)
  saveRDS(tables, file.path(output_dir, "tables.rds"), version = 3)
  dir.create(file.path(output_dir, "tables"), showWarnings = FALSE)
  for (name in names(tables)) write.csv(tables[[name]]$data,
      file.path(output_dir, "tables", paste0(name, ".csv")), row.names = FALSE)
  cochrane_tables <- list(capm_corners = results$capm_corner_example,
    beta_prices = results$beta_prices, beta_restrictions = results$beta_fit_summary,
    beta_contributions = results$beta_contributions, beta_selected = results$beta_selected,
    beta_precision = results$beta_precision$table, sdf_beta_bridge = results$sdf_bridge_table,
    weighting_example = results$weighting_example$table,
    momentum_increment = results$momentum_increment$table)
  saveRDS(cochrane_tables, file.path(output_dir, "cochrane-tables.rds"), version = 3)
  for (name in names(cochrane_tables)) write.csv(cochrane_tables[[name]],
    file.path(output_dir, "tables", paste0("cochrane-", name, ".csv")), row.names = FALSE)
  for (name in names(results)) {
    x <- results[[name]]
    if (is.data.frame(x) && !any(vapply(x, is.list, logical(1)))) {
      out <- as.data.frame(x)
      for (column in names(out)) if (inherits(out[[column]], c("Date", "POSIXt")))
        out[[column]] <- as.character(out[[column]])
      write.csv(out, file.path(output_dir, paste0(name, ".csv")), row.names = FALSE)
    }
  }
  if (figures) {
    dir.create(file.path(output_dir, "figures"), showWarnings = FALSE)
    plots <- get("asset_plots", envir = envir)
    for (name in names(plots)) {
      if (!inherits(plots[[name]], "ggplot")) next
      height <- if (name %in% c("fig-ff3-pricing-errors-by-portfolio", "fig-pricing-errors-characteristics")) 7 else if (name == "fig-ff3-method-fitted-comparison") 7.4 else if (name %in% c("fig-ff3-time-series-fitted-average", "fig-ff4-time-series-fitted-average")) 5.6 else if (name %in% c("fig-cross-sectional-beta-fit", "fig-sdf-fit")) 5.2 else 4.5
      revised <- name %in% c("fig-ff25-risk-return", "fig-ff3-time-series-fitted-average",
        "fig-ff4-time-series-fitted-average", "fig-cross-sectional-beta-fit",
        "fig-sdf-fit", "fig-ff3-method-fitted-comparison")
      if (name == "fig-ff25-risk-return") height <- 4
      ggplot2::ggsave(file.path(output_dir, "figures", paste0(name, ".png")),
          plots[[name]], width = if (revised) 6 else 6.5, height = height, dpi = 180)
    }
  }
  writeLines(capture.output(sessionInfo()), file.path(output_dir, "session-info.txt"))
  invisible(results)
}
