# Export numerical results and standalone figures; no manuscript or book renderer.
save_garch_results <- function(envir, output_dir, figures = TRUE) {
  objects <- c(
    "sp500", "returns", "test_prices", "test_returns", "long_run_variance",
    "theta_full", "omega_vt", "alpha_vt", "beta_vt", "v_full", "v_vt",
    "full_summary", "vt_summary", "full_daily", "vt_daily", "daily_comparison",
    "comparison_tbl", "optimization_audit_tbl", "parameter_count_tbl",
    "objective_surface", "volatility_tbl", "forecast_tbl", "forecast_interval",
    "diag_tests", "acf_tbl", "test_paths", "daily_refits",
    "forecast_comparison", "evaluation_summary", "policy_scores", "update_gains",
    "daily_risk_budget", "exposure_decision", "extended_qlike", "extended_qlike_scores"
  )
  results <- mget(objects, envir = envir, inherits = FALSE)
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  saveRDS(results, file.path(output_dir, "results.rds"), version = 3)
  for (name in objects) {
    if (is.data.frame(results[[name]])) {
      write.csv(results[[name]], file.path(output_dir, paste0(name, ".csv")),
                row.names = FALSE, na = "")
    }
  }
  split <- data.frame(
    sample = c("Training returns", "Test returns"),
    first_date = c(min(results$returns$date), min(results$test_returns$date)),
    last_date = c(max(results$returns$date), max(results$test_returns$date)),
    observations = c(nrow(results$returns), nrow(results$test_returns))
  )
  write.csv(split, file.path(output_dir, "sample_split.csv"), row.names = FALSE)
  losses <- results$policy_scores |>
    dplyr::transmute(model, policy, qlike, mse_scaled = 1e8 * mse)
  write.csv(losses, file.path(output_dir, "forecast_losses.csv"), row.names = FALSE)
  if (figures) {
    dir.create(file.path(output_dir, "figures"), showWarnings = FALSE)
    plots <- get("garch_plots", envir = envir, inherits = FALSE)
    for (name in names(plots)) {
      height <- switch(name, "fig-garch-volatility-forecast" = 7.5,
                       "fig-garch-residual-acf" = 6,
                       "fig-garch-test-proxy" = 7, 4)
      width <- if (name %in% c("fig-garch-volatility-forecast", "fig-garch-test-proxy")) 6.5 else 6
      ggplot2::ggsave(file.path(output_dir, "figures", paste0(name, ".png")),
                      plot = plots[[name]], width = width, height = height, dpi = 200)
    }
  }
  writeLines(capture.output(sessionInfo()), file.path(output_dir, "session-info.txt"))
  invisible(results)
}
