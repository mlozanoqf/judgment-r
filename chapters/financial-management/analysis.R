# Separate illustrative decisions. Within each comparison the dollar amounts
# refer to one date. The order budget stops before collection from the customer.
financial_management_inputs <- list(
  unit_margin = 5,
  fixed_cost = 20,
  opening_investment = 30,
  plans = data.frame(plan = c("Plan A", "Plan B"),
    gross_units = c(16, 20), diverted_units = c(4, 11)),
  alternative_diversion_A = 7,
  debt_face = 80,
  asset_policies = data.frame(
    policy = c("Stable", "Risky", "Risky"),
    state = c("Certain", "Low", "High"),
    probability = c(1, 0.5, 0.5),
    assets = c(100, 60, 140)),
  assets_without_expansion = 60,
  completion_cost = 30, completion_receipt = 40,
  illustrative_offer = 15
)

fm_debt_payoffs <- function(assets, debt_face) {
  stopifnot(is.numeric(assets), length(assets) >= 1L, all(is.finite(assets)),
    all(assets >= 0), is.numeric(debt_face), length(debt_face) == 1L,
    is.finite(debt_face), debt_face >= 0)
  data.frame(shareholders = pmax(assets - debt_face, 0),
             creditor = pmin(assets, debt_face))
}

financial_management_results <- function() {
  ## ---- fm-operating-plans ----
  inputs <- financial_management_inputs
  sensitivity <- transform(inputs$plans[1L, ],
    plan = "Plan A, higher diversion", diverted_units = inputs$alternative_diversion_A)
  plans <- rbind(inputs$plans, sensitivity)
  plans$new_units <- with(plans, gross_units - diverted_units)
  plans$unit_margin <- inputs$unit_margin
  plans$fixed_cost <- inputs$fixed_cost
  plans$opening_investment <- inputs$opening_investment
  plans$operating_cash <- with(plans, unit_margin * new_units - fixed_cost)
  plans$surplus <- with(plans, operating_cash - opening_investment)
  operating_plans <- plans[seq_len(nrow(inputs$plans)), ]
  diversion_sensitivity <- tail(plans, 1L)
  plan_A <- operating_plans[1L, ]

  break_even <- data.frame(
    coverage = c("Incremental fixed cost", "Fixed cost and opening investment"),
    new_units = c(plan_A$fixed_cost, plan_A$fixed_cost + plan_A$opening_investment) /
      plan_A$unit_margin)
  break_even$gross_units <- plan_A$diverted_units + break_even$new_units
  diversion_ceiling <- plan_A$gross_units - break_even$new_units[2L]

  ## ---- fm-debt-states ----
  stopifnot(all(is.finite(inputs$asset_policies$probability)),
    all(inputs$asset_policies$probability >= 0),
    all(abs(rowsum(inputs$asset_policies$probability, inputs$asset_policies$policy) - 1) < 1e-12))
  debt_states <- cbind(inputs$asset_policies,
    fm_debt_payoffs(inputs$asset_policies$assets, inputs$debt_face))
  ## ---- fm-expected-payoffs ----
  payoff_columns <- c("assets", "shareholders", "creditor")
  weighted_payoffs <- debt_states[payoff_columns] * debt_states$probability
  expected_payoffs <- data.frame(policy = unique(debt_states$policy),
    rowsum(as.matrix(weighted_payoffs), debt_states$policy, reorder = FALSE),
    row.names = NULL)

  # The completion decision is made with known collections. Its costs and
  # receipts can be changed independently of the store projections.
  outside <- fm_debt_payoffs(inputs$assets_without_expansion, inputs$debt_face)
  invest_gross <- fm_debt_payoffs(inputs$assets_without_expansion + inputs$completion_receipt,
                                 inputs$debt_face)
  invest_net <- data.frame(shareholders = invest_gross$shareholders - inputs$completion_cost,
                           creditor = invest_gross$creditor)
  minimum_offer <- outside$shareholders - invest_net$shareholders
  creditor_ceiling <- invest_net$creditor - outside$creditor
  renegotiation_thresholds <- data.frame(
    minimum_offer = minimum_offer, creditor_ceiling = creditor_ceiling,
    illustrative_offer = inputs$illustrative_offer, equilibrium_offer = minimum_offer)

  contribution <- c(0, 0, inputs$illustrative_offer, minimum_offer)
  renegotiation_outcomes <- data.frame(
    decision = c("Do not complete", "Invest without contribution",
                 "Invest at illustrative offer", "Invest at equilibrium offer"),
    contribution = contribution,
    shareholders = c(outside$shareholders, rep(invest_net$shareholders, 3L)) + contribution,
    creditor = c(outside$creditor, rep(invest_net$creditor, 3L)) - contribution)

  stopifnot(all(debt_states$shareholders + debt_states$creditor == debt_states$assets),
    minimum_offer > 0, minimum_offer < creditor_ceiling,
    creditor_ceiling <= inputs$completion_cost,
    inputs$illustrative_offer >= 0, inputs$illustrative_offer <= inputs$completion_cost,
    all(abs(renegotiation_outcomes$shareholders[-1L] +
      renegotiation_outcomes$creditor[-1L] - inputs$assets_without_expansion -
      inputs$completion_receipt + inputs$completion_cost) < 1e-10))

  results <- list(inputs = inputs, operating_plans = operating_plans, break_even = break_even,
       diversion_ceiling = diversion_ceiling, diversion_sensitivity = diversion_sensitivity,
       debt_states = debt_states, expected_payoffs = expected_payoffs,
       renegotiation_outcomes = renegotiation_outcomes,
       renegotiation_thresholds = renegotiation_thresholds)
  c(results, fm_additional_results(results), fm_decisions(inputs, debt_states))
}

## ---- fm-incremental-comparison ----
# Margins are dollars per order block; cash amounts use the common date T.
fm_incremental_comparison <- function(gross_units, diverted_units, new_margin,
                                      old_margin, fixed_cost, opening_investment) {
  inputs <- list(gross_units = gross_units, diverted_units = diverted_units,
    new_margin = new_margin, old_margin = old_margin, fixed_cost = fixed_cost,
    opening_investment = opening_investment)
  sizes <- lengths(inputs)
  stopifnot(all(vapply(inputs, function(x) is.numeric(x) && length(x) > 0L &&
    all(is.finite(x)), logical(1))), all(sizes %in% c(1L, max(sizes))))
  x <- as.data.frame(lapply(inputs, rep_len, length.out = max(sizes)))
  stopifnot(all(x$gross_units >= x$diverted_units), all(x$diverted_units >= 0),
    all(x$fixed_cost >= 0), all(x$opening_investment >= 0))
  x$new_units <- x$gross_units - x$diverted_units
  x$new_contribution <- x$new_margin * x$gross_units
  x$displaced_contribution <- x$old_margin * x$diverted_units
  x$incremental_contribution <- x$new_contribution - x$displaced_contribution
  x$operating_cash <- x$incremental_contribution - x$fixed_cost
  x$surplus <- x$operating_cash - x$opening_investment
  x
}

## ---- fm-offer-response ----
# These outcomes condition on the creditor actually making the stated offer.
# A rejected offer is not disbursed and leaves both outside payments unchanged.
fm_offer_response <- function(offers, outside, invest_net, accept_ties = TRUE,
                              cost = financial_management_inputs$completion_cost,
                              owner_cash = cost) {
  stopifnot(is.numeric(offers), length(offers) > 0L,
    all(is.finite(offers)), all(offers >= 0),
    is.numeric(cost), length(cost) == 1L, is.finite(cost), cost >= 0,
    all(offers <= cost),
    is.numeric(owner_cash), length(owner_cash) == 1L,
    is.finite(owner_cash), owner_cash >= 0,
    is.logical(accept_ties), length(accept_ties) == 1L, !is.na(accept_ties),
    nrow(outside) == 1L, nrow(invest_net) == 1L)
  conditional_shareholders <- invest_net$shareholders + offers
  conditional_creditor <- invest_net$creditor - offers
  accepted <- if (accept_ties) conditional_shareholders >= outside$shareholders else
    conditional_shareholders > outside$shareholders
  # An acceptable return alone cannot pay the contractor this morning.
  # Add the two sources before comparing them with the bill. For example,
  # subtracting 10.01 from 30 can leave a floating-point excess over 19.99.
  can_pay <- owner_cash + offers >= cost
  accepted <- accepted & can_pay
  actual_shareholders <- ifelse(accepted, conditional_shareholders, outside$shareholders)
  actual_creditor <- ifelse(accepted, conditional_creditor, outside$creditor)
  data.frame(offer = offers,
    shareholders_if_invest = conditional_shareholders,
    creditor_if_invest = conditional_creditor,
    shareholders_accept = accepted,
    contribution_paid = ifelse(accepted, offers, 0),
    shareholders_after_response = actual_shareholders,
    creditor_after_response = actual_creditor,
    creditor_gain_after_response = actual_creditor - outside$creditor,
    both_strictly_gain = accepted & conditional_shareholders > outside$shareholders &
      conditional_creditor > outside$creditor,
    creditor_weakly_prefers_offer = actual_creditor >= outside$creditor)
}

# Supplement the original results under new names; do not repurpose the
# published one-row diversion_sensitivity object or its earlier CSV.
fm_additional_results <- function(results) {
  inputs <- results$inputs
  A <- results$operating_plans[1L, ]

  ## ---- fm-diversion-sensitivity ----
  diversion_cases <- fm_incremental_comparison(A$gross_units,
    c(A$diverted_units, results$diversion_ceiling, inputs$alternative_diversion_A),
    A$unit_margin, A$unit_margin, A$fixed_cost, A$opening_investment)

  ## ---- fm-margin-sensitivity ----
  common_threshold <- (A$fixed_cost + A$opening_investment) /
    (A$gross_units - A$diverted_units)
  new_threshold <- (A$fixed_cost + A$opening_investment +
    A$unit_margin * A$diverted_units) / A$gross_units
  margin_thresholds <- data.frame(
    margin_convention = c("Common margin", "New margin with old margin fixed"),
    cash_to_cover = c(A$fixed_cost + A$opening_investment,
      A$fixed_cost + A$opening_investment + A$unit_margin * A$diverted_units),
    volume_denominator = c(A$gross_units - A$diverted_units, A$gross_units),
    margin_threshold = c(common_threshold, new_threshold))
  margin_cases <- cbind(case = c("Common margin, original", "Common margin, break-even",
    "Common margin, 4.25", "Unequal margins, 4.25/5", "Unequal margins, break-even"),
    fm_incremental_comparison(A$gross_units, A$diverted_units,
      c(A$unit_margin, common_threshold, 4.25, 4.25, new_threshold),
      c(A$unit_margin, common_threshold, 4.25, A$unit_margin, A$unit_margin),
      A$fixed_cost, A$opening_investment))

  ## ---- fm-all-solvent-payoffs ----
  all_solvent_states <- data.frame(policy = c("Stable", "Dispersed", "Dispersed"),
    state = c("Certain", "Low", "High"), probability = c(1, 0.5, 0.5),
    assets = c(100, 90, 110))
  all_solvent_states <- cbind(all_solvent_states,
    fm_debt_payoffs(all_solvent_states$assets, inputs$debt_face))
  weighted <- all_solvent_states[c("assets", "shareholders", "creditor")] *
    all_solvent_states$probability
  all_solvent_expected_payoffs <- data.frame(
    policy = unique(all_solvent_states$policy),
    rowsum(as.matrix(weighted), all_solvent_states$policy, reorder = FALSE),
    row.names = NULL)
  claim_payoff_grid <- cbind(data.frame(assets = c(0, 60, inputs$debt_face, 100, 140)),
    fm_debt_payoffs(c(0, 60, inputs$debt_face, 100, 140), inputs$debt_face))

  ## ---- fm-offer-grid ----
  outside <- results$renegotiation_outcomes[1L, c("shareholders", "creditor")]
  invest_net <- results$renegotiation_outcomes[2L, c("shareholders", "creditor")]
  offers <- c(8, results$renegotiation_thresholds$minimum_offer,
    inputs$illustrative_offer, results$renegotiation_thresholds$creditor_ceiling, 22)
  offer_grid <- fm_offer_response(offers, outside, invest_net, accept_ties = TRUE)

  ## ---- fm-strict-participation ----
  cent <- 0.01
  strict_offers <- sort(unique(c(offers,
    results$renegotiation_thresholds$minimum_offer + cent)))
  strict_offer_grid <- fm_offer_response(strict_offers, outside, invest_net,
    accept_ties = FALSE)
  # The five rows in print illustrate the response. Check both optima
  # over all feasible cent amounts, including zero and the full cost.
  cents <- seq.int(0, round(100 * inputs$completion_cost)) / 100
  best <- function(ties, owner_cash = inputs$completion_cost) {
    x <- fm_offer_response(cents, outside, invest_net, accept_ties = ties,
                           cost = inputs$completion_cost, owner_cash = owner_cash)
    x[which.max(x$creditor_after_response),
      c("offer", "shareholders_after_response", "creditor_after_response")]
  }
  choices <- rbind(
    data.frame(rule = "Shareholders accept ties", offer_step = NA_real_, best(TRUE)),
    data.frame(rule = "Strict shareholder gain, cent grid", offer_step = cent, best(FALSE)))
  rownames(choices) <- NULL
  constrained <- data.frame(owner_cash = 18, best(TRUE, owner_cash = 18))
  rownames(constrained) <- NULL
  stopifnot(all(claim_payoff_grid$shareholders + claim_payoff_grid$creditor ==
      claim_payoff_grid$assets),
    all(abs(all_solvent_expected_payoffs$assets -
      all_solvent_expected_payoffs$shareholders -
      all_solvent_expected_payoffs$creditor) < 1e-12))

  list(diversion_cases = diversion_cases, margin_cases = margin_cases,
    margin_thresholds = margin_thresholds, all_solvent_states = all_solvent_states,
    all_solvent_expected_payoffs = all_solvent_expected_payoffs,
    claim_payoff_grid = claim_payoff_grid, offer_grid = offer_grid,
    strict_offer_grid = strict_offer_grid, offer_choices = choices,
    constrained_offer = constrained)
}

## ---- fm-friday ----
# The line may fund supplier payments. The 'gap' is cash needed before
# drawing. No future customer receipt is available on Friday.
fm_friday <- function(distribution, cash = 26, payroll = 12,
                      materials = 18, line = 7) {
  amounts <- c(distribution, cash, payroll, materials, line)
  stopifnot(is.numeric(amounts), all(is.finite(amounts)), all(amounts >= 0),
    length(distribution) > 0L, all(lengths(list(cash, payroll, materials, line)) == 1L))
  after_payroll <- cash - payroll
  gap <- pmax(0, materials + distribution - after_payroll)
  draw <- pmin(gap, line, materials)
  data.frame(distribution, available_for_materials = after_payroll - distribution,
    gap, draw, unfunded = gap - draw)
}

## ---- fm-compensation ----
# For fixed pay and effort, the manager compares only the variable amounts.
# The same incremental costs enter cash under both contracts. Recorded
# costs may differ in the performance measure.
fm_rewards <- function(sales = c(24, 28), cost = c(18, 24), recorded = cost,
                       sales_rate = 0.05, contribution_rate = 0.20) {
  stopifnot(length(sales) == 2L, length(cost) == 2L, length(recorded) == 2L,
    length(sales_rate) == 1L, length(contribution_rate) == 1L)
  x <- c(sales, cost, recorded, sales_rate, contribution_rate)
  stopifnot(is.numeric(x), all(is.finite(x)), all(x >= 0))
  bonus <- c(sales_rate * sales, contribution_rate * pmax(0, sales - recorded))
  gross <- rep(sales - cost, 2)
  data.frame(measure = rep(c("Sales", "Contribution"), each = 2),
    order = rep(c("Standard", "Rush"), 2), receipt = rep(sales, 2),
    cost = rep(cost, 2), recorded_margin = rep(sales - recorded, 2),
    before_bonus = gross, bonus, owners = gross - bonus)
}

## ---- fm-funding-range ----
# A contribution is paid only for actual completion. Before any transfer,
# shareholders cover the cost. Limits allow for the outside payments.
fm_funding_range <- function(receipt, existing = 60, debt = 80, cost = 30) {
  amounts <- c(existing, cost, receipt)
  stopifnot(length(receipt) >= 1L, length(existing) == 1L, length(cost) == 1L,
    is.numeric(amounts), all(is.finite(amounts)), all(amounts >= 0))
  without <- fm_debt_payoffs(existing, debt)
  with_job <- fm_debt_payoffs(existing + receipt, debt)
  owner_change <- with_job$shareholders - without$shareholders - cost
  lender_change <- with_job$creditor - without$creditor
  lower <- pmax(0, -owner_change)
  upper <- pmin(cost, lender_change)
  data.frame(receipt, surplus = receipt - cost,
    owner_change, lender_change, lower, upper, feasible = lower <= upper)
}

## ---- fm-covenant ----
# O'Reilly Automotive, Form 10-Q, September 30, 2026, pp. 20-21.
# Twelve months ended September 30, 2026. USD thousands. The additional
# qualifying rent is a separate illustration at fixed taxes and other items.
fm_covenant <- function(extra_rent = 0) {
  stopifnot(is.numeric(extra_rent), length(extra_rent) > 0L,
    all(is.finite(extra_rent)), all(extra_rent >= 0))
  rent <- 614988 - 101996 + extra_rent
  earnings <- (2710099 - extra_rent) + 275063 + rent + 786914 + 544345 + 4249 + 34296
  charges <- 275063 + 14666 + rent
  adjusted_debt <- 7711498 + 197596 + 38502 + 5 * rent
  data.frame(extra_rent, rent, earnings, charges, adjusted_debt,
    coverage = earnings / charges, leverage = adjusted_debt / earnings)
}

fm_decisions <- function(inputs, states) {
  ## ---- fm-priority ----
  priority <- states[states$policy == "Risky", c("state", "assets", "creditor", "shareholders")]
  priority$promised <- inputs$debt_face
  priority$unpaid <- priority$promised - priority$creditor
  rownames(priority) <- NULL
  lower_face <- 60
  lighter <- fm_debt_payoffs(priority$assets, lower_face)
  financing <- data.frame(state = priority$state, assets = priority$assets,
    promised = lower_face, creditor = lighter$creditor,
    new_owners = lighter$shareholders / 4, original_owners = 3 * lighter$shareholders / 4)

  # First compute the change if the job is undertaken in a known state.
  # Only the timing comparison asks about committing before the news.
  job <- inputs$completion_receipt
  cost <- inputs$completion_cost
  debt <- inputs$debt_face
  base <- inputs$assets_without_expansion
  completion <- do.call(rbind, lapply(priority$assets, function(v)
    data.frame(existing = v, fm_funding_range(job, v, debt, cost))))
  # The same net payoff can require different amounts of cash up front.
  c0 <- inputs$illustrative_offer
  gross <- fm_debt_payoffs(base + job, debt)
  amended <- fm_debt_payoffs(base + job, debt - c0)
  terms <- data.frame(contract = c("Conditional contribution", "Conditional debt reduction"),
    owner_funds = c(cost - c0, cost), lender_funds = c(c0, 0),
    owner_receipt = c(gross$shareholders, amended$shareholders),
    lender_receipt = c(gross$creditor, amended$creditor))
  terms$owner_net <- terms$owner_receipt - terms$owner_funds
  terms$lender_net <- terms$lender_receipt - terms$lender_funds

  covenant <- fm_covenant(c(0, 100000))
  filed <- covenant[1L, ]
  # Incremental qualifying rent, in thousands of dollars, holding earnings fixed.
  rent_limits <- data.frame(coverage = filed$earnings / 2.5 - filed$charges,
    leverage = (3.5 * filed$earnings - filed$adjusted_debt) / 5)
  list(friday = fm_friday(c(0, 3, 6)), priority = priority,
    financing = financing, compensation = fm_rewards(),
    misclassified = fm_rewards(recorded = c(18, 20)), completion = completion,
    funding_range = fm_funding_range(c(job, 35, 30, 25), base, debt, cost),
    funding_terms = terms, covenant = covenant, rent_limits = rent_limits)
}
