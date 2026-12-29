cs_read <- function(name) read.csv(file.path(cs_data_dir, name), stringsAsFactors = FALSE)

cs_balance <- cs_read("financing_balance.csv")
cs_maturities <- cs_read("financing_maturities.csv")
cs_borrowings <- cs_read("financing_borrowings.csv")
cs_flows <- cs_read("financing_flows.csv")
cs_bond_terms <- cs_read("financing_bond_case.csv")
cs_sector <- cs_read("sector_beta.csv")
cs_capital <- financing_capital(cs_balance)

cs_annual_flows <- cs_flows[cs_flows$months == 12, ]
cs_annual_flows <- cs_annual_flows[!duplicated(cs_annual_flows$ticker, fromLast = TRUE), ]
cs_annual_flows$interest_cover <- cs_annual_flows$operating_income_musd /
  cs_annual_flows$reported_gross_interest_expense_musd

financing_maturity_chart_inputs <- function(maturities, borrowings) {
  notes <- subset(maturities, ticker == "WMT" & bucket_order <= 5L)
  labels <- c("Short-term", paste0("FY", notes$reported_fiscal_year))
  amount_musd <- c(borrowings$short_borrowings_musd[borrowings$ticker == "WMT"],
    notes$amount_musd)
  data.frame(labels, amount_musd)
}

cs_beta_inputs <- function(raw = Sys.getenv("CAPITAL_BETA_RAW_DIR")) {
  reference <- readRDS(file.path(cs_data_dir, "beta-reference.rds"))
  if (!nzchar(raw)) return(reference)
  observed <- capital_beta_snapshot(raw)
  # Adjusted closes enter a separate vendor cross-check. The regressions
  # use closes and distributions, which must reproduce the edition.
  fields <- setdiff(names(reference), "adjusted_return_gap")
  comparison <- all.equal(observed[fields], reference[fields], tolerance = 1e-10)
  if (!isTRUE(comparison))
    stop("Source beta estimates differ from the edition: ", paste(comparison, collapse = ", "))
  message("Change in adjusted-close diagnostic (basis points): ",
          paste(signif(1e4 * (observed$adjusted_return_gap - reference$adjusted_return_gap), 5),
                collapse = ", "))
  observed
}

cs_disclosed_numbers <- function(beta_snapshot = cs_beta_inputs()) {
  market <- capital_beta_replay(beta_snapshot)
  assumptions <- financing_market_rates(market$valuation_rate)
  weight <- cs_capital["MSFT", "debt_weight"]
  beta_check <- market$closing_prices$close[match(cs_balance$ticker, market$closing_prices$ticker)]
  stopifnot(max(abs(cs_balance$price_usd - beta_check)) < .005)
  rates <- capital_beta_wacc(market$estimates$MSFT$full$hc3, assumptions$risk_free,
    assumptions$equity_premium, 1 - weight, assumptions$debt_cost, assumptions$tax_shield)
  sector_beta <- cs_sector$unlevered_beta *
    (1 + (1 - assumptions$tax_shield) * weight / (1 - weight))
  sector_rate <- financing_wacc(weight, sector_beta, assumptions$risk_free,
    assumptions$equity_premium, assumptions$debt_cost, assumptions$tax_shield)
  funding <- financing_investment()
  follow_on <- financing_follow_on(funding)
  screen <- financing_project_screen(rates, sector_rate$wacc)
  observed <- follow_on$scenarios$year1_cash
  recheck <- do.call(rbind, lapply(observed, function(balance) {
    result <- financing_follow_on(funding, year1_cash = balance)
    data.frame(year1_cash = balance, stress_end = result$scenarios$net_due_date_cash[2],
      result$decisions)
  }))
  list(
    capital_claims = cs_capital, operating_flows = cs_annual_flows,
    walmart_maturities = financing_maturity_chart_inputs(cs_maturities, cs_borrowings),
    residual_returns = financing_equity_payoffs(), issue_yields = financing_issue_rates(cs_bond_terms),
    candidate_betas = financing_screen(market, cs_capital, assumptions),
    microsoft_diagnostics = as.data.frame(market$estimates$MSFT$diagnostics),
    market_assumptions = as.data.frame(assumptions), beta_to_wacc = rates, sector_rate = sector_rate,
    rate_comparison = financing_rate_check(assumptions$debt_cost,
      rates$wacc[rates$point == "Estimate"]),
    project_hurdle = financing_project(rates$wacc),
    project_hurdle_comparison = screen,
    project_revised_wacc = financing_project(rates$wacc[rates$point == "Estimate"],
      annual_cash = 17),
    permanent_debt = financing_mm(), funding_operations = funding$operations,
    project_unlevered = funding$unlevered, funding_offers = funding$summary,
    funding_cash_timeline = funding$timeline,
    follow_on_maturity = follow_on$scenarios, follow_on_decision = follow_on$decisions,
    follow_on_recheck = recheck,
    annual_cash_grid = financing_cash_grid(screen),
    window_sensitivity = financing_windows(market, assumptions, weight),
    transfer_order = financing_transfer_order(funding),
    settlement_timing = financing_settlement(funding),
    financing_flexibility = financing_flexibility(funding, follow_on)
  )
}
