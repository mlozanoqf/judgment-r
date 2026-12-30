# Incremental acquisition and pilot economics. Money is in USD millions
# except per-share amounts. Percentages are represented as decimals.
valuation_acquisition <- function(standalone_equity, shares_m, market_price,
                                  tax, supplier_finance, base_savings = 500) {
  stopifnot(length(standalone_equity) == 1L, is.finite(standalone_equity),
            standalone_equity > 0,
            length(shares_m) == 1L, is.finite(shares_m), shares_m > 0,
            length(market_price) == 1L, is.finite(market_price), market_price > 0,
            length(tax) == 1L, is.finite(tax), tax >= 0, tax < 1,
            length(supplier_finance) == 1L, is.finite(supplier_finance),
            supplier_finance >= 0, length(base_savings) == 1L,
            is.finite(base_savings), base_savings >= 0)

  setup <- data.frame(
    scenario = c("Low", "Base", "High"),
    run_rate_savings = c(300, base_savings, 650),
    discount_rate = c(0.11, 0.105, 0.10),
    terminal_growth = c(0.01, 0.02, 0.02),
    integration_multiplier = c(1.25, 1, 0.80),
    capital_multiplier = c(1.10, 1, 0.90),
    supplier_replacement_share = c(0.35, 0.20, 0.10)
  )
  stopifnot(all(setup$terminal_growth < setup$discount_rate))
  years <- seq_len(5L)
  ramp <- c(0.25, 0.55, 0.80, 1, 1)
  integration_budget <- c(220, 160, 80, 0, 0)
  capital_budget <- c(140, 110, 60, 0, 0)
  seller_share <- 0.30

  schedules <- lapply(seq_len(nrow(setup)), function(index) {
    input <- setup[index, ]
    gross <- ramp * input$run_rate_savings
    after_tax <- gross * (1 - tax)
    integration <- integration_budget * input$integration_multiplier * (1 - tax)
    capital <- capital_budget * input$capital_multiplier
    net <- after_tax - integration - capital
    discount_factor <- (1 + input$discount_rate)^-years
    data.frame(scenario = input$scenario, year = years, ramp = ramp,
               gross_savings = gross, after_tax_savings = after_tax,
               integration_cash = integration, investment = capital,
               net_cash = net, discount_factor = discount_factor,
               present_value = net * discount_factor)
  })
  names(schedules) <- setup$scenario
  schedules_long <- do.call(rbind, unname(schedules))

  explicit_pv <- vapply(schedules, function(x) sum(x$present_value), numeric(1))
  final_recurring <- vapply(schedules, function(x) tail(x$after_tax_savings, 1L),
                            numeric(1))
  next_recurring <- final_recurring * (1 + setup$terminal_growth)
  terminal_value <- next_recurring / (setup$discount_rate - setup$terminal_growth)
  terminal_pv <- terminal_value / (1 + setup$discount_rate)^length(years)
  synergy_pv <- explicit_pv + terminal_pv
  supplier_reserve <- supplier_finance * setup$supplier_replacement_share
  incremental_value <- synergy_pv - supplier_reserve
  ceiling_equity <- standalone_equity + incremental_value
  # A positive bid illustration splits positive incremental value. A loss
  # of incremental value calls for renegotiation or a pass under this rule.
  offer_equity <- standalone_equity + seller_share * incremental_value
  offer_equity[incremental_value <= 0] <- NA_real_
  market_equity <- shares_m * market_price
  comparison <- data.frame(
    scenario = setup$scenario, pv_explicit = unname(explicit_pv),
    year6_recurring = unname(next_recurring), terminal_at_year5 = unname(terminal_value),
    pv_terminal = unname(terminal_pv), pv_operating_synergies = unname(synergy_pv),
    supplier_reserve = supplier_reserve, incremental_value = unname(incremental_value),
    ceiling_equity = unname(ceiling_equity), ceiling_per_share = unname(ceiling_equity / shares_m),
    offer_equity = unname(offer_equity), offer_per_share = unname(offer_equity / shares_m),
    value_left_to_buyer = unname(ceiling_equity - offer_equity),
    ceiling_minus_market = unname(ceiling_equity - market_equity),
    row.names = NULL
  )
  # A literal bid is checked against the total equity budget.
  cents <- floor(100 * comparison$ceiling_per_share)
  surplus <- function(n) {
    gap <- comparison$ceiling_equity - (n / 100) * shares_m
    tol <- 16 * .Machine$double.eps * pmax(1, abs(comparison$ceiling_equity))
    ifelse(abs(gap) <= tol, 0, gap)
  }
  cents <- cents - as.integer(surplus(cents) < 0)
  cents <- cents + as.integer(surplus(cents + 1) >= 0)
  stopifnot(all(surplus(cents) >= 0), all(surplus(cents + 1) < 0))
  # Quote the nearest cent to the illustrative split that still pays a
  # premium over stand-alone equity and stays within the buyer's budget.
  first <- floor(100 * standalone_equity / shares_m) + 1
  premium <- function(n) (n / 100) * shares_m - standalone_equity
  tol <- 16 * .Machine$double.eps * max(1, standalone_equity)
  if (premium(first) <= tol) first <- first + 1
  if (premium(first - 1) > tol) first <- first - 1
  quote_cents <- pmin(pmax(round(comparison$offer_per_share * 100), first), cents)
  quote_cents[first > cents] <- NA_real_
  stopifnot(all(is.na(quote_cents) | (premium(quote_cents) > tol & surplus(quote_cents) >= 0)))
  quote_offer <- quote_cents / 100
  bids <- data.frame(scenario = comparison$scenario,
    limit = comparison$ceiling_per_share, highest_cent = cents / 100,
    surplus_at_limit_cent = surplus(cents), surplus_next_cent = surplus(cents + 1),
    offer = quote_offer, surplus_at_offer = surplus(quote_cents))
  bids[comparison$ceiling_equity < 0, -1] <- NA_real_
  comparison$highest_cent <- bids$highest_cent
  list(inputs = setup, schedule = schedules_long, base_schedule = schedules[["Base"]], bids = bids,
       comparison = comparison, base = comparison[comparison$scenario == "Base", ],
       standalone_equity = standalone_equity, shares_m = shares_m, tax = tax,
       market_price = market_price, market_equity = market_equity,
       seller_surplus_share = seller_share,
       minimum_incremental_at_market = market_equity - standalone_equity)
}

valuation_real_option <- function(favorable_probability = 0.55,
                                  favorable_value = 165, weak_value = 65,
                                  rollout_cost = 100, pilot_cost = 10,
                                  discount_rate = 0.11) {
  stopifnot(length(favorable_probability) == 1L,
            is.finite(favorable_probability), favorable_probability >= 0,
            favorable_probability <= 1,
            length(favorable_value) == 1L, is.finite(favorable_value),
            length(weak_value) == 1L, is.finite(weak_value),
            favorable_value >= weak_value,
            length(rollout_cost) == 1L, is.finite(rollout_cost), rollout_cost >= 0,
            length(pilot_cost) == 1L, is.finite(pilot_cost), pilot_cost >= 0,
            length(discount_rate) == 1L, is.finite(discount_rate), discount_rate >= 0)
  states <- data.frame(state = c("Favorable", "Weak"),
                       probability = c(favorable_probability, 1 - favorable_probability),
                       rollout_value = c(favorable_value, weak_value))
  states$forced_net <- states$rollout_value - rollout_cost
  states$decision <- ifelse(states$forced_net > 0, "Roll out", "Abandon")
  states$flexible_net <- pmax(states$forced_net, 0)
  discount_factor <- 1 / (1 + discount_rate)
  committed_pv <- sum(states$probability * states$forced_net) * discount_factor
  pre_pilot_pv <- sum(states$probability * states$flexible_net) * discount_factor
  flexible_pv <- pre_pilot_pv - pilot_cost
  strategies <- data.frame(
    strategy = c("Decline now", "Commit without pilot", "Pilot and decide"),
    cost_at_decision = c(0, 0, pilot_cost),
    expected_value_year1 = c(0, committed_pv / discount_factor,
                             pre_pilot_pv / discount_factor),
    net_pv = c(0, committed_pv, flexible_pv)
  )
  contributions <- with(states, data.frame(state, probability,
    committed = probability * forced_net, flexible = probability * flexible_net))
  list(states = states, contributions = contributions, strategies = strategies, rollout_cost = rollout_cost,
       pilot_cost = pilot_cost, discount_rate = discount_rate,
       pilot_gain = flexible_pv - max(committed_pv, 0),
       break_even_pilot_cost = pre_pilot_pv - max(committed_pv, 0))
}

## ---- bv-pilot-signals ----
valuation_pilot_signal <- function(pilot, accuracy = 0.80) {
  stopifnot(length(accuracy) == 1L, is.finite(accuracy), accuracy >= 0, accuracy <= 1)
  states <- pilot$states
  signals <- c("Favorable", "Weak")
  likelihood <- matrix(c(accuracy, 1 - accuracy, 1 - accuracy, accuracy),
    nrow = 2L, dimnames = list(states$state, signals))
  joint <- sweep(likelihood, 1L, states$probability, "*")
  signal_probability <- colSums(joint)
  contributions <- sweep(joint, 1L, states$forced_net, "*")
  weighted_rollout <- colSums(contributions)
  # At indifference the buyer does not commit. Ignore only cancellation
  # error relative to the two amounts offsetting one another in each column.
  tied <- abs(weighted_rollout) <= 16 * .Machine$double.eps * colSums(abs(contributions))
  weighted_rollout[tied] <- 0
  conditional_rollout <- ifelse(signal_probability > 0,
    weighted_rollout / signal_probability, NA_real_)
  expected_payoff <- sum(pmax(0, weighted_rollout))
  gross_pv <- expected_payoff / (1 + pilot$discount_rate)
  net_pv <- gross_pv - pilot$pilot_cost
  without_pilot <- pilot$strategies$strategy %in% c("Decline now", "Commit without pilot")
  best_no_pilot <- max(pilot$strategies$net_pv[without_pilot])
  outcomes <- data.frame(signal = signals, favorable = joint[1L, ], weak = joint[2L, ],
    signal_probability = unname(signal_probability),
    conditional_rollout = unname(conditional_rollout),
    decision = ifelse(signal_probability == 0, "Unobserved",
      ifelse(weighted_rollout > 0, "Roll out", "Abandon")), row.names = NULL)
  max_cost <- gross_pv - best_no_pilot
  if (abs(max_cost) <= 16 * .Machine$double.eps * max(gross_pv, best_no_pilot)) max_cost <- 0
  value <- data.frame(accuracy, expected_payoff, gross_pv, cost = pilot$pilot_cost,
    net_pv, best_no_pilot, max_cost)
  list(outcomes = outcomes, value = value)
}

# Pilot fees in increments of USD 0.01 million. Compare the next increment
# with the best no-pilot route, using the unrounded present values.
valuation_pilot_fees <- function(pilot, accuracy = c(1, .8)) {
  do.call(rbind, lapply(accuracy, function(a) {
    v <- valuation_pilot_signal(pilot, a)$value
    units <- max(0, floor(100 * v$max_cost))
    advantage <- function(n) {
      gap <- v$gross_pv - n / 100 - v$best_no_pilot
      tol <- 16 * .Machine$double.eps * max(1, v$gross_pv, v$best_no_pilot)
      if (abs(gap) <= tol) 0 else gap
    }
    if (advantage(units) < 0) units <- units - 1
    if (advantage(units + 1) >= 0) units <- units + 1
    stopifnot(units >= 0, advantage(units) >= 0, advantage(units + 1) < 0)
    data.frame(accuracy = a, limit = v$max_cost, fee = units / 100,
      net_gain = advantage(units), gain_at_next_fee = advantage(units + 1))
  }))
}
