res_module_dir <- local({
  paths <- vapply(sys.frames(), function(frame)
    if (is.null(frame$ofile)) "" else as.character(frame$ofile)[1], character(1))
  dirname(normalizePath(tail(paths[nzchar(paths)], 1), mustWork = TRUE))
})
source(file.path(res_module_dir, "..", "support", "results-runtime.R"), local = TRUE)
res_init("if-greeks", res_module_dir, environment())
source(file.path(res_module_dir, "..", "if-option-properties", "helpers.R"), local = TRUE)
source(file.path(res_module_dir, "..", "if-option-properties", "spx-sample.R"), local = TRUE)
source(file.path(res_module_dir, "helpers.R"), local = TRUE)
source(file.path(res_module_dir, "spx-hedges.R"), local = TRUE)
res_result_names <- c("g_parameters", "g_initial", "g_wings", "g_adjusted",
  "g_inputs", "g_composition", "g_composition_adjusted", "g_single", "g_raw_initial", "g_raw_adjusted",
  "g_measures", "g_menu", "g_ledger", "g_local", "g_scenario_states",
  "g_scenario_values", "g_scenario_excess", "g_scenarios_full", "g_state_measures",
  "g_higher_derivatives", "g_higher_comparison", "g_higher_terms",
  "g_path_knots", "g_path", "g_path_milestones", "g_plot_payoff", "g_plot_spot",
  "g_plot_gamma", "g_plot_higher")

# Stable result labels allow the exposition to follow the financial decision.
# The calculations stay in analysis.R; this records the complete table payload.
kable <- function(x, caption = NULL, label = NULL, ...) {
  key <- if (is.null(label)) sprintf("if-greeks-table-%02d", length(res_tables) + 1L) else label
  res_tables[[key]] <<- list(data = x, caption = caption,
    arguments = list(...), block = res_current_block)
  invisible(x)
}
res_result_names <- c(res_result_names, "g_selected_width", "g_gamma_reduction",
  "g_terminal_account", "g_terminal_ledger", "g_terminal_states",
  "g_rate_comparison", "g_rate_curvatures", "g_spx_hedges")
