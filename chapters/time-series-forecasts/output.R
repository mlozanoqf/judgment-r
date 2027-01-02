# Export results, not the book or manuscript.
collect_fpp3_results <- function(envir) {
  objects <- c("beer", "beer_tbls", "beer_train", "beer_test", "windows", "beer_fc",
    "mape_table", "sn_mape", "beer_zoom", "beer_sn_fc", "beer_ets_fc", "ets_mape",
    "beer_arima_fc", "arima_mape", "beer_nnet_fc", "nnet_mape", "mape_updated",
    "fpp3_fc", "x11_components", "seats_components", "model_details",
    "model_coefficients", "model_statistics", "conditional_horizons",
    "x11_reconstruction", "x11_level_change", "x11_level_pct",
    "ets_states", "ets_manual", "ets_max_difference", "ets_intervals", "ets_test_bands", "nnar_test_bands", "updated", "relative_error",
    "arima_acf", "arima_peak", "arima_correlograms", "arima_candidate_diagnostics")
  mget(objects, envir = envir, inherits = FALSE)
}
save_fpp3_results <- function(envir, output_dir, figures = TRUE) {
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  x <- collect_fpp3_results(envir)
  saveRDS(x, file.path(output_dir, "results.rds"), version = 3)
  saveRDS(x$mape_updated, file.path(output_dir, "mape_updated.rds"))
  saveRDS(x$fpp3_fc, file.path(output_dir, "fpp3_fc.rds"))
  write.csv(x$mape_updated, file.path(output_dir, "forecast-accuracy.csv"), row.names = FALSE)
  write.csv(as.data.frame(x$beer), file.path(output_dir, "monthly-sales.csv"), row.names = FALSE)
  fc <- x$fpp3_fc |> as_tibble() |> select(.model, date, .mean)
  fc$date <- as.character(fc$date)
  write.csv(fc, file.path(output_dir, "point-forecasts.csv"), row.names = FALSE)
  write.csv(x$conditional_horizons, file.path(output_dir, "conditional-horizons.csv"),
            row.names = FALSE)
  for (name in c("x11_components", "seats_components")) {
    out <- as.data.frame(x[[name]])
    out$date <- as.character(out$date)
    write.csv(out, file.path(output_dir, paste0(name, ".csv")), row.names = FALSE)
  }
  write.csv(as.data.frame(x$ets_manual), file.path(output_dir, "ets-reconstruction.csv"), row.names = FALSE)
  write.csv(mutate(x$ets_test_bands, month = as.character(month)),
            file.path(output_dir, "ets-test-bands.csv"), row.names = FALSE)
  write.csv(mutate(x$nnar_test_bands, month = as.character(month)),
            file.path(output_dir, "nnar-test-bands.csv"), row.names = FALSE)
  if (figures) {
    dir.create(file.path(output_dir, "figures"), showWarnings = FALSE)
    plots <- get("fpp3_plots", envir = envir, inherits = FALSE)
    for (name in names(plots)) {
      height <- if (name == "fig-fpp3-conditional-horizons") 5.2 else
        if (name %in% c("fig-fpp3-arima-identification", "fig-fpp3-nnar-architecture")) 4.7 else
        if (name %in% c("sales-x11-decomposition", "sales-seats-decomposition", "ets-state-components", "arima-residuals")) 6 else 4
      ggplot2::ggsave(file.path(output_dir, "figures", paste0(name, ".png")),
                      plot = plots[[name]], width = 6.5, height = height, dpi = 180)
    }
  }
  writeLines(capture.output(sessionInfo()), file.path(output_dir, "session-info.txt"))
  invisible(x)
}
