## ---- if-greeks-case ----
res_current_block <- "if-greeks-case"
g_parameters <- list(S0 = 50, K = 50, sigma = .30, r = .05, tau = .5,
  multiplier = 100, contracts = 10, equity = 20000, fee = 1, day_basis = 365,
  gamma_reduction_target = .80, width_menu = c(2.5, 5, 7.5, 10),
  scenario_day = 30, later_day = 90, path_days = seq(0, 60, by = 12))
stopifnot(g_parameters$K > max(g_parameters$width_menu),
  g_parameters$tau > max(g_parameters$scenario_day, g_parameters$later_day,
    g_parameters$path_days) / g_parameters$day_basis)
g_initial <- data.frame(Type = c("call", "put"), Strike = g_parameters$K,
  Quantity = -g_parameters$contracts, Multiplier = g_parameters$multiplier)
g_inputs <- data.frame(Parameter = c("Initial stock price", "Central strike",
  "Volatility", "Risk-free rate", "Remaining maturity", "Day-count basis",
  "Contract multiplier", "Contracts per leg", "Common equity",
  "Fee per contract per execution"),
  Value = unlist(g_parameters[c("S0", "K", "sigma", "r", "tau", "day_basis",
    "multiplier", "contracts", "equity", "fee")], use.names = FALSE),
  Unit = c("USD", "USD", "annual decimal", "annual continuous decimal", "years",
    "calendar days per year", "shares per contract", "contracts", "USD", "USD"))
kable(g_inputs, label = "if-greeks-table-01",
  caption = "Hypothetical Day 0 inputs and accounting conventions.")
g_composition <- data.frame(Instrument = c("Central call", "Central put"),
  Strike = g_initial$Strike, Contracts = g_initial$Quantity,
  Multiplier = g_initial$Multiplier,
  Unit_price = c(c.bs(g_parameters$S0, g_parameters$K, g_parameters$r,
    g_parameters$tau, g_parameters$sigma),
    p.bs(g_parameters$S0, g_parameters$K, g_parameters$r,
      g_parameters$tau, g_parameters$sigma)))
kable(g_composition, label = "if-greeks-table-02",
  caption = "Initial short straddle; a negative contract count denotes a short position.")

## ---- if-greeks-measures ----
res_current_block <- "if-greeks-measures"
g_raw_initial <- greeks_case_measures(g_initial, g_parameters)
g_call <- greeks_bs(g_parameters$S0, g_parameters$K, g_parameters$r,
  g_parameters$tau, g_parameters$sigma, "call")
g_put <- greeks_bs(g_parameters$S0, g_parameters$K, g_parameters$r,
  g_parameters$tau, g_parameters$sigma, "put")
g_single <- data.frame(Measure = c("Value", "Delta", "Gamma", "Theta per day",
  "Vega per pp", "Rho per pp"),
  Call = greeks_scaled(g_call, g_parameters$day_basis)[1:6],
  Put = greeks_scaled(g_put, g_parameters$day_basis)[1:6],
  Unit = c("USD", "USD / USD", "USD / USD squared", "USD / day",
    "USD / volatility pp", "USD / rate pp"), row.names = NULL)
kable(g_single, label = "if-greeks-table-03",
  caption = "Per-share European option values and the five main sensitivities at Day 0.")

## ---- if-greeks-design ----
res_current_block <- "if-greeks-design"
g_menu <- do.call(rbind, lapply(g_parameters$width_menu, function(width) {
  wings <- greeks_wings(g_parameters, width)
  added <- greeks_case_measures(wings, g_parameters)
  total <- greeks_case_measures(rbind(g_initial, wings), g_parameters)
  reduction <- 100 * (1 - abs(total[["Gamma"]]) / abs(g_raw_initial[["Gamma"]]))
  data.frame(Wing_width = width, Added_premium = added[["Value"]],
    Gamma_reduction_pct = reduction, Residual_delta = total[["Delta"]],
    Meets_80pct = reduction >= 100 * g_parameters$gamma_reduction_target)
}))
kable(g_menu, label = "if-greeks-table-05",
  caption = "Predeclared wing widths with the common contract count; all bound terminal option payments.")
g_qualifying <- g_menu[g_menu$Meets_80pct, , drop = FALSE]
if (!nrow(g_qualifying)) stop("No wing width in the declared menu meets the initial gamma mandate.")
g_selected_width <- g_qualifying$Wing_width[which.min(g_qualifying$Added_premium)]
g_wings <- greeks_wings(g_parameters, g_selected_width)
g_adjusted <- rbind(g_initial, g_wings)

## ---- if-greeks-ledger ----
res_current_block <- "if-greeks-ledger"
g_raw_adjusted <- greeks_case_measures(g_adjusted, g_parameters)
g_measures <- data.frame(Measure = g_single$Measure, Unit = g_single$Unit,
  Initial = greeks_scaled(g_raw_initial, g_parameters$day_basis)[1:6],
  Adjusted = greeks_scaled(g_raw_adjusted, g_parameters$day_basis)[1:6], row.names = NULL)
g_initial_account <- greeks_account(g_initial, g_parameters$S0,
  g_parameters$sigma, 0, g_parameters, close = FALSE)
g_adjusted_account <- greeks_account(g_adjusted, g_parameters$S0,
  g_parameters$sigma, 0, g_parameters, close = FALSE)
g_ledger <- data.frame(Component = c("Common equity before trades", "Option mark at inception",
  "Entry fee paid", "Cash after entry", "Wealth just after entry", "Hypothetical exit fee"),
  Initial = c(g_parameters$equity, g_raw_initial[["Value"]],
    g_initial_account[["Entry_fee"]], g_initial_account[["Cash0"]],
    g_initial_account[["Wealth"]], g_parameters$fee * sum(abs(g_initial$Quantity))),
  Adjusted = c(g_parameters$equity, g_raw_adjusted[["Value"]],
    g_adjusted_account[["Entry_fee"]], g_adjusted_account[["Cash0"]],
    g_adjusted_account[["Wealth"]], g_parameters$fee * sum(abs(g_adjusted$Quantity))))
kable(g_ledger, label = "if-greeks-table-06",
  caption = "Separate option and cash ledgers in USD; no broker margin schedule is imposed.")
kable(g_measures, label = "if-greeks-table-04",
  caption = "Option-position values and sensitivities after quantities and multipliers; cash is separate.")
g_composition_adjusted <- data.frame(Instrument = c("Call", "Put", "Call", "Put"),
  Strike = g_adjusted$Strike,
  Initial = c(g_initial$Quantity, rep(0, nrow(g_wings))),
  Adjusted = g_adjusted$Quantity)

## ---- if-greeks-local ----
res_current_block <- "if-greeks-local"
g_local <- do.call(rbind, lapply(c(-5, -2, -1, 1, 2, 5), function(move) {
  approximation <- greeks_taylor(g_raw_initial, dS = move)
  actual <- greeks_value(g_initial, g_parameters$S0 + move,
    g_parameters$sigma, g_parameters$tau, g_parameters$r) - g_raw_initial[["Value"]]
  data.frame(Spot = g_parameters$S0 + move, Exact_change = actual,
    Delta_only = approximation[["Delta"]],
    Delta_gamma = approximation[["Delta_gamma"]],
    DG_error = approximation[["Delta_gamma"]] - actual)
}))
kable(g_local, label = "if-greeks-table-07",
  caption = "Immediate spot changes for the initial option position; all value changes and errors are USD.")

## ---- if-greeks-scenarios ----
res_current_block <- "if-greeks-scenarios"
g_scenario_states <- data.frame(State = c("Spot down", "Spot up", "Volatility up",
  "Rate up", "Rate down", "Bear and vol up", "Bull and vol up",
  "Quiet and vol down", "Severe bear", "Severe bull", "Later unchanged"),
  Day = c(rep(0, 5), rep(g_parameters$scenario_day, 5), g_parameters$later_day),
  Spot = g_parameters$S0 + c(-2, 2, 0, 0, 0, -5, 5, 0, -10, 10, 0),
  Volatility = g_parameters$sigma + c(0, 0, .05, 0, 0, .10, .05, -.10, .15, .15, 0),
  Rate = g_parameters$r + c(0, 0, 0, .01, -.01, rep(0, 6)))
stopifnot(all(g_scenario_states$Spot > 0), all(g_scenario_states$Volatility > 0))
kable(g_scenario_states, label = "if-greeks-table-08",
  caption = "Predeclared hypothetical states; future cash accrues at the inception rate and rate shocks occur at Day 0.")
g_scenarios_full <- do.call(rbind, lapply(seq_len(nrow(g_scenario_states)), function(j) {
  state <- g_scenario_states[j, ]
  a <- greeks_account(g_initial, state$Spot, state$Volatility,
    state$Day / g_parameters$day_basis, g_parameters, rate = state$Rate)
  b <- greeks_account(g_adjusted, state$Spot, state$Volatility,
    state$Day / g_parameters$day_basis, g_parameters, rate = state$Rate)
  data.frame(State = state$State, Day = state$Day,
    Initial_value = a[["Value"]], Adjusted_value = b[["Value"]],
    Initial_wealth = a[["Wealth"]], Adjusted_wealth = b[["Wealth"]],
    Initial_PnL = a[["PnL"]], Adjusted_PnL = b[["PnL"]],
    Initial_excess = a[["Excess"]], Adjusted_excess = b[["Excess"]])
}))
g_scenario_values <- g_scenarios_full[, c("State", "Day", "Initial_value", "Adjusted_value")]
kable(g_scenario_values, label = "if-greeks-table-09",
  caption = "Full option revaluation at the stated date, before liquidating; negative values are liabilities in USD.")
g_scenario_excess <- transform(g_scenarios_full[, c("State", "Day", "Initial_excess", "Adjusted_excess")],
  Adjustment_effect = Adjusted_excess - Initial_excess)
kable(g_scenario_excess, label = "if-greeks-table-10",
  caption = "Liquidation profit in excess of the common cash benchmark, after entry and exit fees; USD.")
g_state_measures <- do.call(rbind, lapply(c(6, 8), function(j) {
  state <- g_scenario_states[j, ]
  a <- greeks_scaled(greeks_case_measures(g_initial, g_parameters,
    state$Spot, state$Volatility, g_parameters$tau - state$Day / g_parameters$day_basis,
    state$Rate), g_parameters$day_basis)
  b <- greeks_scaled(greeks_case_measures(g_adjusted, g_parameters,
    state$Spot, state$Volatility, g_parameters$tau - state$Day / g_parameters$day_basis,
    state$Rate), g_parameters$day_basis)
  data.frame(State = state$State, Measure = names(a)[2:6], Initial = a[2:6],
    Adjusted = b[2:6], row.names = NULL)
}))
kable(g_state_measures, label = "if-greeks-table-11",
  caption = "Sensitivities recalculated in two future states; daily theta and one-percentage-point vega and rho.")
g_gamma_reduction <- data.frame(State = c("Initial", "Bear and vol up", "Quiet and vol down"),
  Initial_gamma = c(g_raw_initial[["Gamma"]], g_state_measures$Initial[g_state_measures$Measure == "Gamma"]),
  Adjusted_gamma = c(g_raw_adjusted[["Gamma"]], g_state_measures$Adjusted[g_state_measures$Measure == "Gamma"]))
g_gamma_reduction$Reduction_pct <- 100 * (1 - abs(g_gamma_reduction$Adjusted_gamma) /
  abs(g_gamma_reduction$Initial_gamma))

## ---- if-greeks-rate-check ----
res_current_block <- "if-greeks-rate-check"
g_rate_curvatures <- c(Initial = greeks_rate_curvature(g_initial, g_parameters),
  Adjusted = greeks_rate_curvature(g_adjusted, g_parameters))
g_rate_comparison <- do.call(rbind, lapply(c("Initial", "Adjusted"), function(name) {
  positions <- if (name == "Initial") g_initial else g_adjusted
  measures <- if (name == "Initial") g_raw_initial else g_raw_adjusted
  do.call(rbind, lapply(c(-.01, .01), function(dr) {
    account <- greeks_account(positions, g_parameters$S0, g_parameters$sigma,
      0, g_parameters, rate = g_parameters$r + dr)
    data.frame(Case = paste(name, if (dr > 0) "+1 pp" else "-1 pp"),
      Rho_term = measures[["Rho"]] * dr,
      Curvature_term = .5 * g_rate_curvatures[[name]] * dr^2,
      Exact_change = account[["Value"]] - measures[["Value"]],
      Account_PnL = account[["PnL"]])
  }))
}))
kable(g_rate_comparison, label = "if-greeks-rate-comparison",
  caption = "Immediate rate shocks: option-value changes and account profit after round-trip fees, in USD.")

## ---- if-greeks-terminal ----
res_current_block <- "if-greeks-terminal"
g_terminal_account <- greeks_account(g_adjusted, 0, g_parameters$sigma,
  g_parameters$tau, g_parameters, close = TRUE)
g_terminal_ledger <- data.frame(Quantity = c("Net option premium received",
  "Opening fee", "Cash after entry", "Cash grown to maturity", "Terminal option payment",
  "Final liquidation fee", "Final account wealth", "Nominal profit or loss",
  "Cash benchmark at maturity", "Profit or loss relative to cash"),
  Value = c(-g_raw_adjusted[["Value"]], g_terminal_account[["Entry_fee"]],
    g_terminal_account[["Cash0"]], g_terminal_account[["Cash"]],
    g_terminal_account[["Value"]], g_terminal_account[["Exit_fee"]],
    g_terminal_account[["Wealth"]], g_terminal_account[["PnL"]],
    g_parameters$equity * exp(g_parameters$r * g_parameters$tau),
    g_terminal_account[["Excess"]]))
kable(g_terminal_ledger, label = "if-greeks-terminal-ledger",
  caption = "Worst terminal account outcome under the stated premiums, cash accrual and liquidation-fee convention; USD.")
g_terminal_states <- do.call(rbind, lapply(c(0, g_parameters$K - g_selected_width,
  g_parameters$K, g_parameters$K + g_selected_width, 2 * g_parameters$K), function(spot) {
  a <- greeks_account(g_adjusted, spot, g_parameters$sigma,
    g_parameters$tau, g_parameters)
  data.frame(Spot = spot, Option_payment = a[["Value"]], Wealth = a[["Wealth"]],
    Nominal_PnL = a[["PnL"]], Excess_PnL = a[["Excess"]])
}))

## ---- if-greeks-higher ----
res_current_block <- "if-greeks-higher"
g_higher_derivatives <- data.frame(Measure = c("Vanna, raw", "Vanna per volatility pp",
  "Volga, raw", "Volga per squared volatility pp"),
  Unit = c("USD / (USD times decimal volatility)", "USD / (USD times volatility pp)",
    "USD / squared decimal volatility", "USD / squared volatility pp"),
  Initial = c(g_raw_initial[["Vanna"]], g_raw_initial[["Vanna"]] / 100,
              g_raw_initial[["Volga"]], g_raw_initial[["Volga"]] / 10000),
  Adjusted = c(g_raw_adjusted[["Vanna"]], g_raw_adjusted[["Vanna"]] / 100,
               g_raw_adjusted[["Volga"]], g_raw_adjusted[["Volga"]] / 10000))
kable(g_higher_derivatives, label = "if-greeks-table-12", caption = "Higher-order option-position derivatives with explicit volatility scaling.")
g_higher_shocks <- data.frame(Shock = c("Down 2, vol plus 5 pp", "Up 2, vol plus 5 pp",
  "Down 5, vol plus 10 pp", "Up 5, vol plus 10 pp"),
  dS = c(-2, 2, -5, 5), dsigma = c(.05, .05, .10, .10))
g_higher_terms <- do.call(rbind, lapply(seq_len(nrow(g_higher_shocks)), function(j) {
  s <- g_higher_shocks[j, ]
  a <- greeks_taylor(g_raw_adjusted, dS = s$dS, dsigma = s$dsigma)
  exact <- greeks_value(g_adjusted, g_parameters$S0 + s$dS, g_parameters$sigma + s$dsigma,
    g_parameters$tau, g_parameters$r) -
    g_raw_adjusted[["Value"]]
  data.frame(Shock = s$Shock, Exact = exact, as.list(a), check.names = FALSE)
}))
g_higher_comparison <- data.frame(Shock = g_higher_terms$Shock, Exact = g_higher_terms$Exact,
  Core = g_higher_terms$Core, Higher = g_higher_terms$Higher,
  Higher_error = g_higher_terms$Higher - g_higher_terms$Exact)
kable(g_higher_comparison, label = "if-greeks-table-13", caption = "Immediate adjusted-position changes with joint spot and volatility shocks; exact and Taylor values in USD.")

## ---- if-greeks-path ----
res_current_block <- "if-greeks-path"
g_path_knots <- data.frame(Day = g_parameters$path_days,
  Spot = g_parameters$S0 + c(0, 3, -3, 1, -7, -4),
  Volatility = g_parameters$sigma + c(0, -.03, .08, .01, .20, .10))
kable(g_path_knots, label = "if-greeks-table-14", caption = "A predeclared sixty-calendar-day stress path, linearly interpolated between these knots.")
g_path <- data.frame(Day = seq.int(0, max(g_path_knots$Day)),
  Spot = approx(g_path_knots$Day, g_path_knots$Spot, xout = seq.int(0, max(g_path_knots$Day)))$y,
  Volatility = approx(g_path_knots$Day, g_path_knots$Volatility, xout = seq.int(0, max(g_path_knots$Day)))$y)
g_path$Tau <- g_parameters$tau - g_path$Day / g_parameters$day_basis
for (label in c("Initial", "Adjusted")) {
  positions <- if (label == "Initial") g_initial else g_adjusted
  result <- t(vapply(seq_len(nrow(g_path)), function(j) {
    state <- g_path[j, ]
    account <- greeks_account(positions, state$Spot, state$Volatility,
      state$Day / g_parameters$day_basis, g_parameters)
    measures <- greeks_scaled(greeks_portfolio(positions, state$Spot,
      state$Volatility, state$Tau, g_parameters$r), g_parameters$day_basis)
    c(Excess = account[["Excess"]], Wealth = account[["Wealth"]],
      PnL = account[["PnL"]], Delta = measures[["Delta"]], Gamma = measures[["Gamma"]],
      Vega_pp = measures[["Vega_pp"]], Theta_day = measures[["Theta_day"]],
      Rho_pp = measures[["Rho_pp"]])
  }, numeric(8)))
  colnames(result) <- paste0(label, "_", colnames(result))
  g_path <- cbind(g_path, result)
}
g_path_milestones <- g_path[g_path$Day %in% g_path_knots$Day,
  c("Day", "Initial_Excess", "Adjusted_Excess", "Initial_Gamma", "Adjusted_Gamma")]
rownames(g_path_milestones) <- NULL
kable(g_path_milestones, label = "if-greeks-table-15", caption = "Hypothetical close-out snapshots along the fixed path; the positions are not rebalanced or liquidated daily.")

## ---- fig-if-greeks-payoff ----
res_current_block <- "fig-if-greeks-payoff"
g_payoff_knots <- g_parameters$K + c(-g_selected_width, 0, g_selected_width)
g_plot_payoff <- data.frame(Spot = sort(unique(c(
  seq(max(0, g_parameters$K - 3 * g_selected_width),
    g_parameters$K + 3 * g_selected_width, length.out = 301), g_payoff_knots))))
g_plot_payoff$Initial <- vapply(g_plot_payoff$Spot, function(s)
  greeks_value(g_initial, s, g_parameters$sigma, 0, g_parameters$r), numeric(1))
g_plot_payoff$Adjusted <- vapply(g_plot_payoff$Spot, function(s)
  greeks_value(g_adjusted, s, g_parameters$sigma, 0, g_parameters$r), numeric(1))
res_plot_begin("fig-if-greeks-payoff")
local({
  op <- par(no.readonly = TRUE)
  on.exit({par(op); par(cex = op$cex, mex = op$mex)})
  par(mfrow = c(1, 1), mar = c(6.5, 4.8, 1.2, 1))
  plot(g_plot_payoff$Spot, g_plot_payoff$Initial, type = "l", lwd = 2.5,
    col = "#C55C16", ylim = range(g_plot_payoff[, c("Initial", "Adjusted")]),
    xlab = expression(S[T]), ylab = "Terminal option payment (USD)", xaxt = "n")
  axis(1, at = sort(unique(c(pretty(range(g_plot_payoff$Spot)), g_payoff_knots))))
  lines(g_plot_payoff$Spot, g_plot_payoff$Adjusted, col = "#165A96", lwd = 2.5)
  abline(h = c(0, -g_parameters$contracts * g_parameters$multiplier * g_selected_width),
    col = adjustcolor("grey40", .4), lty = 3)
  abline(v = g_payoff_knots, col = adjustcolor("grey40", .35), lty = 3)
  points(g_payoff_knots, c(-1, 0, -1) * g_parameters$contracts *
    g_parameters$multiplier * g_selected_width, pch = 16, col = "#165A96")
  bound <- -g_parameters$contracts * g_parameters$multiplier * g_selected_width
  text(mean(range(g_plot_payoff$Spot)),
    bound - .10 * diff(range(g_plot_payoff[, c("Initial", "Adjusted")])),
    labels = paste("Adjusted bound", paste(format(bound, big.mark = ","), "USD"), sep = "\n"),
    col = "#165A96", cex = .8)
  legend(grconvertX(.5, "ndc", "user"), grconvertY(.025, "ndc", "user"),
    legend = c("Initial short straddle", "Adjusted with wings"),
    col = c("#C55C16", "#165A96"), lwd = 2.5, ncol = 2,
    xjust = .5, yjust = 0, xpd = NA, bty = "n", cex = .8)
})
res_plot_end("fig-if-greeks-payoff", NULL)

## ---- fig-if-greeks-spot-risk ----
res_current_block <- "fig-if-greeks-spot-risk"
g_plot_spot <- data.frame(Spot = sort(unique(c(seq(max(.01, g_parameters$S0 - 15),
  g_parameters$S0 + 15, length.out = 121), g_parameters$K))))
g_plot_spot$Initial <- vapply(g_plot_spot$Spot, function(s)
  greeks_account(g_initial, s, g_parameters$sigma,
    g_parameters$scenario_day / g_parameters$day_basis, g_parameters)[["Excess"]], numeric(1))
g_plot_spot$Adjusted <- vapply(g_plot_spot$Spot, function(s)
  greeks_account(g_adjusted, s, g_parameters$sigma,
    g_parameters$scenario_day / g_parameters$day_basis, g_parameters)[["Excess"]], numeric(1))
res_plot_begin("fig-if-greeks-spot-risk")
local({
  op <- par(no.readonly = TRUE)
  on.exit({par(op); par(cex = op$cex, mex = op$mex)})
  par(mfrow = c(1, 1), mar = c(6.5, 4.8, 1.2, 1))
  plot(g_plot_spot$Spot, g_plot_spot$Initial, type = "l", lwd = 2.5,
    col = "#C55C16", ylim = range(g_plot_spot[, c("Initial", "Adjusted")]),
    xlab = paste("Stock price at Day", g_parameters$scenario_day, "(USD)"), ylab = "Excess P&L (USD)")
  lines(g_plot_spot$Spot, g_plot_spot$Adjusted, col = "#165A96", lwd = 2.5)
  abline(h = 0, col = "grey65", lty = 3)
  legend(grconvertX(.5, "ndc", "user"), grconvertY(.025, "ndc", "user"),
    legend = c("Initial short straddle", "Adjusted with wings"),
    col = c("#C55C16", "#165A96"), lwd = 2.5, ncol = 2,
    xjust = .5, yjust = 0, xpd = NA, bty = "n", cex = .8)
})
res_plot_end("fig-if-greeks-spot-risk", NULL)

## ---- fig-if-greeks-gamma ----
res_current_block <- "fig-if-greeks-gamma"
g_plot_gamma <- data.frame(Spot = sort(unique(c(seq(max(.01, g_parameters$S0 - 15),
  g_parameters$S0 + 15, length.out = 121), g_parameters$K))))
g_plot_gamma$Initial <- vapply(g_plot_gamma$Spot, function(s)
  greeks_portfolio(g_initial, s, g_parameters$sigma, g_parameters$tau, g_parameters$r)[["Gamma"]], numeric(1))
g_plot_gamma$Adjusted <- vapply(g_plot_gamma$Spot, function(s)
  greeks_portfolio(g_adjusted, s, g_parameters$sigma, g_parameters$tau, g_parameters$r)[["Gamma"]], numeric(1))
res_plot_begin("fig-if-greeks-gamma")
local({
  op <- par(no.readonly = TRUE)
  on.exit({par(op); par(cex = op$cex, mex = op$mex)})
  par(mfrow = c(1, 1), mar = c(6.5, 4.8, 1.2, 1))
  plot(g_plot_gamma$Spot, g_plot_gamma$Initial, type = "l", lwd = 2.5,
    col = "#C55C16", ylim = range(g_plot_gamma[, c("Initial", "Adjusted")]),
    xlab = "Stock price at Day 0 (USD)", ylab = "Position gamma (1/USD)")
  lines(g_plot_gamma$Spot, g_plot_gamma$Adjusted, col = "#165A96", lwd = 2.5)
  abline(h = 0, col = "grey65", lty = 3)
  legend(grconvertX(.5, "ndc", "user"), grconvertY(.025, "ndc", "user"),
    legend = c("Initial short straddle", "Adjusted with wings"),
    col = c("#C55C16", "#165A96"), lwd = 2.5, ncol = 2,
    xjust = .5, yjust = 0, xpd = NA, bty = "n", cex = .8)
})
res_plot_end("fig-if-greeks-gamma", NULL)

## ---- fig-if-greeks-higher ----
res_current_block <- "fig-if-greeks-higher"
g_plot_higher <- data.frame(dS = seq(-5, 5, .1))
g_plot_higher$Exact <- vapply(g_plot_higher$dS, function(dS)
  greeks_value(g_adjusted, g_parameters$S0 + dS, g_parameters$sigma + .05,
    g_parameters$tau, g_parameters$r) - g_raw_adjusted[["Value"]], numeric(1))
g_plot_higher$Core <- vapply(g_plot_higher$dS, function(dS)
  greeks_taylor(g_raw_adjusted, dS, .05)[["Core"]], numeric(1))
g_plot_higher$Higher <- vapply(g_plot_higher$dS, function(dS)
  greeks_taylor(g_raw_adjusted, dS, .05)[["Higher"]], numeric(1))
res_plot_begin("fig-if-greeks-higher")
local({
  op <- par(no.readonly = TRUE)
  on.exit({par(op); par(cex = op$cex, mex = op$mex)})
  par(mfrow = c(1, 1), mar = c(6.5, 4.8, 1.2, 1))
  plot(g_plot_higher$dS, g_plot_higher$Exact, type = "l", lwd = 2.5,
    col = "black", ylim = range(g_plot_higher[, c("Exact", "Core", "Higher")]),
    xlab = "Immediate stock-price change (USD)", ylab = "Option-value change (USD)")
  lines(g_plot_higher$dS, g_plot_higher$Core, col = "#C55C16", lwd = 2, lty = 2)
  lines(g_plot_higher$dS, g_plot_higher$Higher, col = "#165A96", lwd = 2, lty = 3)
  legend(grconvertX(.5, "ndc", "user"), grconvertY(.025, "ndc", "user"),
    legend = c("Full revaluation", "Core Greeks", "With vanna and volga"),
    col = c("black", "#C55C16", "#165A96"), lwd = 2.5, lty = c(1, 2, 3), ncol = 3,
    xjust = .5, yjust = 0, xpd = NA, bty = "n", cex = .75)
})
res_plot_end("fig-if-greeks-higher", NULL)

## ---- fig-if-greeks-path ----
res_current_block <- "fig-if-greeks-path"
res_plot_begin("fig-if-greeks-path")
local({
  op <- par(no.readonly = TRUE)
  on.exit({par(op); par(cex = op$cex, mex = op$mex)})
  par(mfrow = c(1, 1), mar = c(6.5, 4.8, 1.2, 1))
  plot(g_path$Day, g_path$Initial_Excess, type = "l", lwd = 2.5,
    col = "#C55C16", ylim = range(g_path[, c("Initial_Excess", "Adjusted_Excess")]),
    xlab = "Elapsed calendar days", ylab = "Excess P&L (USD)")
  lines(g_path$Day, g_path$Adjusted_Excess, col = "#165A96", lwd = 2.5)
  abline(h = 0, col = "grey65", lty = 3)
  points(g_path$Day[g_path$Day %in% g_path_knots$Day],
    g_path$Initial_Excess[g_path$Day %in% g_path_knots$Day], pch = 16, col = "#C55C16")
  points(g_path$Day[g_path$Day %in% g_path_knots$Day],
    g_path$Adjusted_Excess[g_path$Day %in% g_path_knots$Day], pch = 16, col = "#165A96")
  legend(grconvertX(.5, "ndc", "user"), grconvertY(.025, "ndc", "user"),
    legend = c("Initial short straddle", "Adjusted with wings"),
    col = c("#C55C16", "#165A96"), lwd = 2.5, ncol = 2,
    xjust = .5, yjust = 0, xpd = NA, bty = "n", cex = .8)
})
res_plot_end("fig-if-greeks-path", NULL)
## ---- if-greeks-spx-hedge ----
res_current_block <- "if-greeks-spx-hedge"
g_spx_hedges <- spx_replay_summary(res_module_dir, "spx-hedges", spx_hedge_comparison)
res_capture("if-greeks-spx-hedge", { g_spx_hedges$comparison })
