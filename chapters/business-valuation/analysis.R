## ---- bv-data ----
bv <- valuation_inputs(file.path(bv_module_dir, "data"))
bv_history <- within(bv$history, {
  margin_pct <- 100 * ebit / revenue
  cash_less_capex <- cash_flow_ops - capex
  working_capital <- receivables + inventory - trade_ap
})
bv_basis <- data.frame(
  Input = c("Fiscal year-end accounts", "Cover-page shares", "Market close",
    "U.S. Treasury yield", "Market risk premium estimate", "Management guidance"),
  As_of = c("2025-12-31", "2026-02-23", "2026-03-04", "2026-03-03",
    "2026-01-01", "FY 2026"),
  Known_on = c("2026-02-27", "2026-02-27", "2026-03-04", "2026-03-03",
    "2026-01-23", "2026-02-04"))

## ---- bv-asset ----
inventory_step <- bv$note[["inventory_replacement_cost_approx"]] - bv$last$inventory
debt_step <- bv$note[["senior_debt_book"]] - bv$note[["senior_debt_fair"]]
bv_asset <- data.frame(
  Item = c("Book common equity", "Inventory replacement cost adjustment",
    "Senior notes fair-value adjustment", "Partially adjusted carrying amount"),
  Amount = c(bv$last$equity, inventory_step, debt_step,
    bv$last$equity + inventory_step + debt_step))

## ---- bv-central ----
bv_scenarios <- split(bv$scenarios, factor(bv$scenarios$scenario, levels = bv$scenarios$scenario))
bv_base <- bv_scenarios[["Central"]]
q <- bv$quote
stopifnot(isTRUE(all.equal(bv_base$revenue_2026,
    mean(q[c("guidance_sales_low", "guidance_sales_high")]))),
  isTRUE(all.equal(bv_base$margin_y1, mean(q[c("guidance_margin_low", "guidance_margin_high")]))),
  isTRUE(all.equal(bv_base$capex_2026, mean(q[c("guidance_capex_low", "guidance_capex_high")]))),
  bv_base$erp == q[["implied_erp"]], bv_base$beta_asset == q[["industry_asset_beta"]],
  bv_base$tax == q[["guidance_tax"]])
bv_rates <- valuation_cost_of_capital(bv, bv_base)
bv_value <- valuation_dcf(bv, bv_base)
bv_path <- bv_value$path
bv_supplier <- valuation_dcf(bv, bv_base, debt_like_supplier = TRUE)
bv_repurchase_hit <- bv$note[["repurchase_investment_2026_thru_filing"]] / bv$shares_m
bv_bridge <- data.frame(
  Item = c("PV of dated forecast cash flows", "PV of terminal value",
    "Value of operations", "Cash added", "Funded debt deducted", "Common equity"),
  Amount = c(bv_value$pv_explicit, bv_value$pv_terminal, bv_value$ev,
    bv$cash, -bv$fair_debt, bv_value$equity))

## ---- bv-scenario-inputs ----
bv_scenario_inputs <- valuation_scenario_inputs(bv_scenarios)

## ---- bv-scenarios ----
bv_scenario_values <- lapply(bv_scenarios, function(row) valuation_dcf(bv, row))
bv_value_table <- valuation_scenario_table(bv_scenario_values)
bv_rates_check <- do.call(rbind, lapply(bv_scenarios, function(row) valuation_rate_check(bv, row)))
bv_sensitivity <- valuation_grid(bv, bv_base)

bv_inverse <- valuation_reverse(bv, bv_base)

## ---- bv-peer ----
bv_peer <- valuation_public_peers(bv)
bv_AZO <- bv_peer[bv_peer$ticker == "AZO", ]
bv_peer_values <- c(bv_AZO$ev_ebit * bv$last$ebit,
                    bv_AZO$ev_ebitda * (bv$last$ebit + bv$last$da))
bv_peer_bridge <- data.frame(
  Basis = c("AutoZone EV / EBIT", "AutoZone EV / EBITDA"),
  Multiple = c(bv_AZO$ev_ebit, bv_AZO$ev_ebitda),
  Operations = bv_peer_values,
  Equity = bv_peer_values + bv$cash - bv$fair_debt,
  Per_share = (bv_peer_values + bv$cash - bv$fair_debt) / bv$shares_m)
bv_AAP <- bv_peer[bv_peer$ticker == "AAP", ]
bv_AAP_ebit_proxy <- bv_AAP$ebit + bv_AAP$restructure_sga
bv_AAP_da_proxy <- bv_AAP$da - bv_AAP$restructure_da
bv_peer_adjustment <- data.frame(Basis = c("Reported", "Specified restructuring adjustment"),
  EBIT = c(bv_AAP$ebit, bv_AAP_ebit_proxy),
  DA = c(bv_AAP$da, bv_AAP_da_proxy))
bv_peer_adjustment$EBITDA <- with(bv_peer_adjustment, EBIT + DA)
bv_peer_adjustment$Multiple <- bv_AAP$ev / bv_peer_adjustment$EBITDA
bv_precedents <- transform(bv$precedents, headline_to_ebitda = consideration / ebitda)

## ---- bv-acquisition ----
bv_acquisition <- valuation_acquisition(bv_value$equity, bv$shares_m, bv$price,
  bv_base$tax, bv$note[["supplier_finance"]])
# The same cash-flow calculation, solved for recurring gross savings.
bv_savings_gap <- function(savings) {
  test <- valuation_acquisition(bv_value$equity, bv$shares_m, bv$price,
    bv_base$tax, bv$note[["supplier_finance"]], base_savings = savings)
  test$base$ceiling_minus_market
}
bv_savings_at_quote <- uniroot(bv_savings_gap, c(0, 5000), tol = 1e-10)$root

## ---- bv-pilot ----
bv_option <- valuation_real_option()
bv_signal <- valuation_pilot_signal(bv_option)
bv_fees <- valuation_pilot_fees(bv_option)
bv_accuracy_limit <- uniroot(function(a) {
  v <- valuation_pilot_signal(bv_option, a)$value
  v$net_pv - v$best_no_pilot
}, c(.5, 1), tol = 1e-12)$root

## ---- bv-reconcile ----
bv_value_lenses <- valuation_lenses(bv_value_table, bv_peer_bridge, bv_acquisition)

bv_outputs <- list(history = bv_history, information_dates = bv_basis, asset_bridge = bv_asset,
  central_forecast = bv_path, operations_bridge = bv_bridge, scenarios = bv_value_table,
  scenario_inputs = bv_scenario_inputs, rate_check = bv_rates_check,
  supplier_forecast = bv_supplier$path, bids = bv_acquisition$bids,
  savings_at_quote = bv_savings_at_quote, pilot_fees = bv_fees,
  option_contributions = bv_option$contributions, accuracy_limit = bv_accuracy_limit,
  central_sensitivity = bv_sensitivity, implied_expectations = bv_inverse,
  peers = bv_peer, peer_adjustment = bv_peer_adjustment,
  comparable_prices = bv_peer_bridge, precedents = bv_precedents,
  acquisition_schedule = bv_acquisition$schedule, acquisition = bv_acquisition$comparison,
  option_states = bv_option$states, option_strategies = bv_option$strategies,
  value_lenses = bv_value_lenses, cost_of_capital = bv_rates, base = bv_value, supplier = bv_supplier,
  repurchase_price_effect = bv_repurchase_hit, option_pilot_gain = bv_option$pilot_gain,
  acquisition_full = bv_acquisition, option_signals = bv_signal$outcomes,
  option_signal_value = bv_signal$value)
