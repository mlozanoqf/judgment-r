script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])
module <- dirname(normalizePath(script, mustWork = TRUE))
source(file.path(module, "setup.R"))
source(file.path(module, "analysis.R"))
stopifnot(abs(payment_from_goal - quarterly_payment) < quarterly_tolerance)

args <- commandArgs(trailingOnly = TRUE)
output <- if (length(args)) args[1] else file.path(dirname(dirname(module)), "output", basename(module))
dir.create(output, recursive = TRUE, showWarnings = FALSE)
states <- data.frame(cash = state_cash, expected = state_expected, value = state_value)
machine <- data.frame(year, keep, replace, incremental, discounted)
continuation <- data.frame(discount_rate = k_grid, continuation_values)
names(continuation)[-1L] <- paste0("growth_", 100 * g_grid, "_pct")
saveRDS(list(bond = bond, cash = cash, yield = yield,
             coupon_value = coupon_value, principal_value = principal_value,
             price_residual = residual(yield), price_tolerance = price_tolerance,
             spot = spot, discount_factors = discount_factors,
             reference_value = reference_value, state_prob = state_prob,
             state_price = state_price, states = states, machine = machine,
             project_rate = project_rate, maximum_price = maximum_price, npv = npv,
             bond_wealth = list(rate = reinvestment_rate, wealth = terminal_wealth,
                                annual_return = wealth_return),
             bond_decision = bond_decision, fee = fee, fee_limit = fee_limit,
             shift_without_fee = shift_without_fee, shift_with_fee = shift_with_fee,
             credit = list(discount = safe_discount, quote = credit_quote,
                           cash = credit_cash, implied = implied_prob,
                           independent = independent_prob, repriced = credit_repriced,
                           reference = credit_reference, recovery = recovery_at_quote),
             machine_decision = machine_decision, maintenance_limit = maintenance_limit,
             savings_cutoff = savings_cutoff, installation_cost = installation_cost,
             machine_joint = machine_joint, minimum_share = minimum_share,
             break_even_net = break_even_net,
             continuation = continuation, explicit_cash = explicit_cash,
             first_terminal_cash = first_terminal_cash, asking_price = asking_price,
             base_explicit = base_explicit, base_continuation = base_continuation,
             continuation_share = continuation_share, growth_limit = growth_limit,
             financing_fee = list(face = loan_face, upfront_fee = loan_upfront_fee,
                                  proceeds = second_loan_proceeds,
                                  cost = second_loan_cost,
                                  first_repayment = first_loan_repayment,
                                  second_repayment = second_loan_repayment,
                                  repayment_for_same_proceeds = second_loan_same_proceeds),
             bond_payment_repricing = payment_repricing,
             credit_components = list(safe = safe_component, good = good_component,
                                      implied_state_price = implied_state_price),
             machine_offer = list(ceiling = revised_ceiling,
                                  quote = revised_installation_quote,
                                  margin = revised_margin),
             continuation_hurdle = list(today = continuation_needed_today,
                                        at_H = continuation_needed_at_H),
             reinvestment_cases = reinvestment_cases,
             savings = list(goal = saving_goal, rate = saving_rate,
                            ordinary = saving_payment, due = saving_due_payment,
                            deferred = saving_deferred_payment, zero = saving_zero_payment),
             auto_loan = list(principal = car_principal, rate = monthly_rate,
                              payment = car_payment, interest = car_interest,
                              term_at_higher_payment = exact_term,
                              shorter_final_payment = shorter_last,
                              adjusted_final_payment = car_adjusted_last),
             quarterly_loan = list(payment = quarterly_payment,
                                   implied_rate = implied_quarterly_rate,
                                   effective_annual = quarterly_annual_cost,
                                   final_balance = quarterly_final_balance),
             quarterly_checks = list(remaining_pv_after_first = quarterly_remaining_pv,
                                     net_proceeds = quarterly_net_proceeds,
                                     period_cost_with_fee = quarterly_cost_with_fee,
                                     effective_annual_with_fee = quarterly_annual_with_fee),
             machine_break_even_rate = project_break_even_rate,
             quarterly_prepayment = list(reserve_rate = reserve_rate,
                                         payoff_quote = payoff_quote,
                                         payoff_ceiling = payoff_ceiling,
                                         gain = payoff_gain),
             quarterly_comparison = list(rate = second_quarterly_rate,
                                         payment = second_quarterly_payment,
                                         indifference_fee = indifference_fee,
                                         rate_at_indifference = rate_at_indifference,
                                         comparison_fees = comparison_fees,
                                         costs_at_comparison_fees = cost_at_comparison_fees),
             forward_year2 = forward_year2,
             revised_offer_break_even = offer_break_even,
             car_comparison = car_comparison,
             contractual_loan_pv = c(single_payment = single_payment_pv,
                                     quarterly = quarterly_pv(quarterly_rate)),
             bond_curve_comparison = bond_curve_comparison,
             distribution_comparison = distribution_comparison,
             revised_offer = data.frame(paid_to_seller, invested_today,
                                        received_from_seller, investment_at_year_2,
                                        wealth_at_year_2),
             lender_repayments = data.frame(months = c(12L, 12L, 6L),
                                            first = first_lender_repayments,
                                            second = second_lender_repayments,
                                            cheaper = cheaper_lender),
             maturity_shifts = list(increase = maturity_shift, outlay = purchase_outlay,
                                    value = maturity_values, margin = maturity_margins),
             treasury_spot = list(payments = treasury_payments, value = treasury_reference,
                                  ceiling = treasury_ceiling, margin = treasury_purchase_margin),
             dated_offer = c(delay = wait_cost, original_margin = initial_margin),
             order_credit = list(value = friday_value, gains = credit_gains),
             balloon = list(extra = balloon, terms = balloon_terms, rate = balloon_rate,
                            reserve = balloon_reserve, closing_before_extra = before_lump_sum,
                            pv_extra = pv_balloon, final_after_cent_payments = balloon_last_cent),
             between_coupons = list(quote = clean_quote, days = elapsed_days,
                                    period = coupon_days, accrued = accrued, invoice = invoice,
                                    yield = between_yield, payments = between_payments,
                                    yield_using_clean_only = clean_only_yield),
             price_change_per_dollar = per_dollar_decline,
             scale_comparison = list(cash = alternatives, measures = machine_scale,
                                     at_crossover = crossing, matching_price = matching_price),
             revised_quote_checks = quote_checks,
             machine_rebuild = rebuilt, machine_no_buyer = no_buyer,
             distribution_timing = list(year5 = next_distributions,
                                        one_time_value = one_time_value)),
        file.path(output, "results.rds"))
write.csv(order_timing, file.path(output, "order-timing.csv"), row.names = FALSE)
write.csv(car_exit, file.path(output, "month-32.csv"), row.names = FALSE)
write.csv(switch_at_32, file.path(output, "refinancing.csv"), row.names = FALSE)
write.csv(state_match, file.path(output, "policy-state-match.csv"), row.names = FALSE)
write.csv(priced_policies, file.path(output, "policy-values.csv"), row.names = FALSE)
write.csv(vf_cent_limits, file.path(output, "cent-limits.csv"), row.names = FALSE)
write.csv(vf_car_pv, file.path(output, "car-present-values.csv"), row.names = FALSE)

write.csv(saving_schedule, file.path(output, "savings-schedule.csv"), row.names = FALSE)
write.csv(car_schedule, file.path(output, "car-amortization.csv"), row.names = FALSE)
write.csv(car_cent_schedule, file.path(output, "car-amortization-cents.csv"), row.names = FALSE)
write.csv(shorter_schedule, file.path(output, "car-amortization-shorter.csv"), row.names = FALSE)
write.csv(car_comparison, file.path(output, "car-loan-comparison.csv"), row.names = FALSE)
write.csv(quarterly_schedule, file.path(output, "quarterly-loan.csv"), row.names = FALSE)
write.csv(states, file.path(output, "state-values.csv"))
write.csv(machine, file.path(output, "machine-cash-flows.csv"), row.names = FALSE)
write.csv(rebuilt$operations, file.path(output, "machine-operations.csv"), row.names = FALSE)
write.csv(rebuilt$flows, file.path(output, "machine-rebuild.csv"), row.names = FALSE)
write.csv(bond_decision, file.path(output, "bond-decision.csv"), row.names = FALSE)
write.csv(bond_curve_comparison, file.path(output, "bond-curve-comparison.csv"), row.names = FALSE)
write.csv(payment_repricing, file.path(output, "bond-payment-repricing.csv"), row.names = FALSE)
write.csv(treasury_payments, file.path(output, "bond-treasury-spot.csv"), row.names = FALSE)
write.csv(machine_decision, file.path(output, "machine-decision.csv"), row.names = FALSE)
write.csv(machine_joint, file.path(output, "machine-joint-scenarios.csv"), row.names = FALSE)
write.csv(continuation, file.path(output, "continuation-values.csv"), row.names = FALSE)
write.csv(reinvestment_cases, file.path(output, "continuation-reinvestment.csv"),
          row.names = FALSE)
write.csv(distribution_comparison, file.path(output, "continuation-decision-at-ask.csv"),
          row.names = FALSE)
write.csv(balloon_schedule, file.path(output, "car-amortization-balloon.csv"), row.names = FALSE)
write.csv(balloon_terms, file.path(output, "car-balloon-comparison.csv"), row.names = FALSE)
write.csv(balloon_reserve, file.path(output, "car-balloon-reserve.csv"), row.names = FALSE)
write.csv(between_payments, file.path(output, "bond-between-coupons.csv"), row.names = FALSE)
write.csv(machine_scale, file.path(output, "machine-scale.csv"), row.names = FALSE)
write.csv(data.frame(year, t(alternatives)), file.path(output, "machine-scale-flows.csv"),
          row.names = FALSE)
write.csv(quote_checks, file.path(output, "machine-revised-quote.csv"), row.names = FALSE)
write.csv(additional_limits, file.path(output, "extra-cent-limits.csv"), row.names = FALSE)
draw_figure <- function(name, render) {
  png(file.path(output, name), width = 1200, height = 620, res = 170)
  on.exit(dev.off())
  render()
}
# Vector output keeps the date and balance labels legible when enlarged.
cash_flow_diagram <- function(name, height, render) {
  pdf(file.path(output, name), width = 6, height = height)
  on.exit(dev.off())
  render()
}
cash_flow_diagram("saving-dates.pdf", 2.35, function() {
  saving_timeline(saving_dates, saving_deferred_dates, saving_goal)
})
cash_flow_diagram("car-balance.pdf", 3.7, function() car_loan_plot(car_schedule))
cash_flow_diagram("continuation-timeline.pdf", 2.6, function() {
  continuation_timeline(explicit_cash, first_terminal_cash, base_k, base_g)
})
draw_figure("bond-timeline.png", function() bond_timeline(bond, cash))
draw_figure("bond-yield-curve.png", function() bond_yield_curve(bond, bond_price, yield))
draw_figure("bond-spot-curve.png", function() bond_spot_curve(bond$years, spot))
draw_figure("machine-frontier.png", function() {
  machine_frontier_plot(machine_joint, maintenance_frontier, minimum_share,
                        higher_maintenance)
})

## ---- vf-one-year-offer ----
# Hold either today's amount or the payment in one year fixed.
price <- revised_budget
payment <- 100
factor_one_year <- 1 + revised_rate
today <- c(price, price, payment / factor_one_year)
year_one <- c(payment, price * factor_one_year, payment)
investor <- data.frame(
  option = c("Accept the offer", sprintf("Invest the same $%g at %g%%", price, 100 * revised_rate),
             sprintf("Invest at %g%% to receive $%g", 100 * revised_rate, payment)),
  paid_today_usd = today, received_in_one_year_usd = year_one)
borrower <- data.frame(
  option = c("Accept the loan offer", sprintf("Borrow the same $%g at %g%%", price, 100 * revised_rate),
             sprintf("Borrow at %g%% with a $%g repayment", 100 * revised_rate, payment)),
  received_today_usd = today, repaid_in_one_year_usd = year_one)
stopifnot(abs(today[3] - today[1] - initial_margin) < 1e-12,
          abs(year_one[1] - year_one[2] - end_gap) < 1e-12)
write.csv(investor, file.path(output, "investor-comparison.csv"), row.names = FALSE)
write.csv(borrower, file.path(output, "borrower-comparison.csv"), row.names = FALSE)
writeLines(capture.output(sessionInfo()), file.path(output, "session-info.txt"))
