## ---- vf-revised-offer ----
revised_budget <- 97
revised_rate <- 0.05
revised_years <- 2L
paid_to_seller <- c(0, 90)
received_from_seller <- c(0, 100)
invested_today <- revised_budget - paid_to_seller
investment_at_year_2 <- invested_today * (1 + revised_rate)^revised_years
wealth_at_year_2 <- received_from_seller + investment_at_year_2
revised_advantage <- diff(wealth_at_year_2)

## ---- vf-date-checks ----
wait_cost <- 100 / (1 + revised_rate) - 100 / (1 + revised_rate)^revised_years
initial_margin <- 100 / (1 + revised_rate) - revised_budget
price_cut <- revised_budget - paid_to_seller[2L]
end_gap <- 100 - revised_budget * (1 + revised_rate)
stopifnot(abs(initial_margin * (1 + revised_rate) - end_gap) < 1e-12,
          abs(initial_margin + price_cut - wait_cost -
              revised_advantage / (1 + revised_rate)^revised_years) < 1e-12)

## ---- vf-order-credit ----
# Two different alternatives to granting the same 60 days of credit.
order_rate_60d <- .01
collection <- 24
supplier_bill <- 18
friday_value <- collection / (1 + order_rate_60d)
credit_gains <- c(lose_sale = friday_value - supplier_bill,
                  cash_sale = friday_value - collection)
stopifnot(abs(diff(credit_gains) - (supplier_bill - collection)) < 1e-10)

## ---- vf-rate-conventions ----
loan_face <- 100
monthly_rate <- 0.12 / 12
monthly_factor <- 1 + monthly_rate
simple_two_months <- loan_face * (1 + 2 * monthly_rate)
compound_two_months <- loan_face * monthly_factor^2
quarterly_rate <- monthly_factor^3 - 1
annual_rate <- 0.123
continuous_rate <- log1p(annual_rate)

## ---- vf-financing-fee ----
first_loan_repayment <- loan_face * monthly_factor^12
second_loan_repayment <- loan_face * (1 + annual_rate)
loan_upfront_fee <- 0.40
second_loan_proceeds <- loan_face - loan_upfront_fee
second_loan_cost <- second_loan_repayment / second_loan_proceeds - 1
second_loan_same_proceeds <- loan_face * (1 + second_loan_cost)

## ---- vf-lender-comparison ----
first_loan_six_months <- loan_face * monthly_factor^6
second_loan_six_months <- loan_face * sqrt(1 + annual_rate)
first_lender_repayments <- c(first_loan_repayment, first_loan_repayment,
                             first_loan_six_months)
second_lender_repayments <- c(second_loan_repayment, second_loan_same_proceeds,
                              second_loan_six_months)
cheaper_lender <- ifelse(first_lender_repayments < second_lender_repayments,
                         "First", "Second")

## ---- vf-quarterly-future ----
# Value the four receipts at month 12, at the quarterly loan rate.
quarterly_accumulation <- sum((1 + quarterly_rate)^(3:0))
payment_from_goal <- first_loan_repayment / quarterly_accumulation

## ---- vf-saving-plan ----
annuity_pv_factor <- function(i, n) {
  if (i == 0) return(n)
  -expm1(-n * log1p(i)) / i
}

annuity_fv_factor <- function(i, n) annuity_pv_factor(i, n) * (1 + i)^n

saving_goal <- 1000000
saving_years <- 20L
saving_rate <- 0.08
saving_payment <- saving_goal / annuity_fv_factor(saving_rate, saving_years)
saving_schedule <- data.frame(year = seq_len(saving_years), opening = 0,
                              interest = 0, deposit = saving_payment, closing = 0)
saving_balance <- 0
for (t in saving_schedule$year) {
  interest <- saving_rate * saving_balance
  closing <- saving_balance + interest + saving_payment
  saving_schedule[t, c("opening", "interest", "closing")] <-
    c(saving_balance, interest, closing)
  saving_balance <- closing
}

## ---- vf-saving-timing ----
dated_value <- function(payment, dates, at, i) {
  sum(payment * (1 + i)^(at - dates))
}
saving_dates <- saving_schedule$year
saving_due_payment <- saving_payment / (1 + saving_rate)
saving_deferred_dates <- 3:saving_years
saving_deferred_payment <- saving_goal /
  annuity_fv_factor(saving_rate, length(saving_deferred_dates))
saving_zero_payment <- saving_goal / saving_years
a <- annuity_pv_factor(saving_rate, saving_years)
deferred_pv <- saving_deferred_payment *
  annuity_pv_factor(saving_rate, length(saving_deferred_dates)) / (1 + saving_rate)^2
saving_check <- c(
  tail(saving_schedule$closing, 1) - saving_goal,
  dated_value(saving_payment, saving_dates, 0, saving_rate) - saving_payment * a,
  dated_value(saving_payment, saving_dates, saving_years, saving_rate) - saving_goal,
  dated_value(saving_payment, saving_dates - 1L, 0, saving_rate) -
    saving_payment * a * (1 + saving_rate),
  dated_value(saving_payment, saving_dates - 1L, saving_years, saving_rate) -
    saving_goal * (1 + saving_rate),
  dated_value(saving_due_payment, saving_dates - 1L, saving_years, saving_rate) - saving_goal,
  dated_value(saving_deferred_payment, saving_deferred_dates, 0, saving_rate) - deferred_pv,
  dated_value(saving_deferred_payment, saving_deferred_dates, saving_years, saving_rate) -
    saving_goal,
  dated_value(saving_zero_payment, saving_dates, saving_years, 0) - saving_goal
)
stopifnot(max(abs(saving_check)) < 1e-7,
          annuity_pv_factor(0, saving_years) == saving_years,
          annuity_fv_factor(0, saving_years) == saving_years)

## ---- vf-car-loan ----
loan_schedule <- function(principal, i, payments) {
  schedule <- data.frame(month = seq_along(payments), opening = 0,
                         interest = 0, payment = payments, principal = 0,
                         closing = 0)
  balance <- principal
  for (t in schedule$month) {
    interest <- i * balance
    reduction <- payments[t] - interest
    closing <- balance - reduction
    schedule[t, c("opening", "interest", "principal", "closing")] <-
      c(balance, interest, reduction, closing)
    balance <- closing
  }
  schedule
}

car_principal <- 300000
car_months <- 36L
car_payment <- car_principal / annuity_pv_factor(monthly_rate, car_months)
car_schedule <- loan_schedule(car_principal, monthly_rate,
                              rep(car_payment, car_months))
car_interest <- sum(car_schedule$interest)
stopifnot(abs(sum(car_schedule$principal) - car_principal) < 1e-7,
          abs(tail(car_schedule$closing, 1)) < 1e-7,
          abs(dated_value(car_payment, car_schedule$month, 0, monthly_rate) -
                car_principal) < 1e-7)

## ---- vf-car-loan-alternatives ----
rounded_payment <- round(car_payment, 2)
car_rounded_prefix <- loan_schedule(car_principal, monthly_rate,
                                    rep(rounded_payment, car_months - 1L))
car_adjusted_last <- tail(car_rounded_prefix$closing, 1) * monthly_factor
car_cent_schedule <- loan_schedule(car_principal, monthly_rate,
  c(car_rounded_prefix$payment, round(car_adjusted_last, 2)))

higher_payment <- 11000
if (higher_payment <= car_principal * monthly_rate)
  stop("The payment must exceed the first month's interest to repay the loan.")
exact_term <- -log1p(-car_principal * monthly_rate / higher_payment) /
  log1p(monthly_rate)
# A term exactly at a month-end needs no extra installment.
tolerance <- 32 * .Machine$double.eps * max(1, exact_term)
shorter_months <- max(1L, ceiling(exact_term - tolerance))
payments <- rep(higher_payment, shorter_months)
provisional <- loan_schedule(car_principal, monthly_rate, payments)
shorter_last <- tail(provisional$opening, 1) * monthly_factor
payments[shorter_months] <- shorter_last
shorter_schedule <- loan_schedule(car_principal, monthly_rate, payments)

car_comparison <- data.frame(
  plan = c("Contractual", "Accelerated"),
  regular_payment = c(car_payment, higher_payment),
  last_month = c(tail(car_schedule$month, 1L), tail(shorter_schedule$month, 1L)),
  last_payment = c(tail(car_schedule$payment, 1L), tail(shorter_schedule$payment, 1L)),
  total_paid = c(sum(car_schedule$payment), sum(shorter_schedule$payment)),
  interest = c(car_interest, sum(shorter_schedule$interest)))
car_interest_saved <- car_comparison$interest[1L] - car_comparison$interest[2L]
low_payment_schedule <- loan_schedule(car_principal, monthly_rate, 2500)
stopifnot(abs(tail(car_cent_schedule$closing, 1)) <= 0.005,
          abs(tail(shorter_schedule$closing, 1)) < 1e-7,
          abs(dated_value(shorter_schedule$payment, shorter_schedule$month,
                          0, monthly_rate) - car_principal) < 1e-7,
          max(abs(car_comparison$total_paid - car_principal - car_comparison$interest)) < 1e-7,
          low_payment_schedule$closing[1] > car_principal)

## ---- vf-car-opportunity ----
advantage <- function(r) {
  dated_value(car_schedule$payment, car_schedule$month, 0, r) -
    dated_value(shorter_schedule$payment, shorter_schedule$month, 0, r)
}
vf_car_rates <- c(.005, monthly_rate, .015)
vf_car_pv <- data.frame(monthly_rate = vf_car_rates,
  benefit_of_accelerating = vapply(vf_car_rates, advantage, numeric(1)))
vf_car_pv

## ---- vf-car-balloon ----
balloon <- 90000
stopifnot(is.finite(balloon), balloon >= 0, balloon <= car_principal)
pv_balloon <- balloon / monthly_factor^car_months
regular <- (car_principal - pv_balloon) /
  annuity_pv_factor(monthly_rate, car_months)
due <- rep(regular, car_months)
due[car_months] <- regular + balloon
balloon_schedule <- loan_schedule(car_principal, monthly_rate, due)
before_lump_sum <- tail(balloon_schedule$opening, 1) * monthly_factor - regular
balloon_interest <- sum(balloon_schedule$interest)
stopifnot(abs(before_lump_sum - balloon) < 1e-7,
          abs(tail(balloon_schedule$closing, 1)) < 1e-7,
          abs(dated_value(due, seq_len(car_months), 0, monthly_rate) -
                car_principal) < 1e-7)

## ---- vf-car-reserve ----
payment_relief <- car_payment - regular
reserve_yields <- c(monthly_rate, 0.005)
accumulated <- vapply(reserve_yields, function(i)
  dated_value(payment_relief, seq_len(car_months), car_months, i), numeric(1))
required_saving <- balloon / vapply(reserve_yields, annuity_fv_factor,
                                    numeric(1), n = car_months)
balloon_reserve <- data.frame(monthly_rate = reserve_yields, accumulated,
  shortfall = balloon - accumulated, required_saving,
  monthly_budget = regular + required_saving)
stopifnot(abs(accumulated[1] - balloon) < 1e-7,
          abs(regular + required_saving[1] - car_payment) < 1e-7)

## ---- vf-car-balloon-audit ----
balloon_terms <- data.frame(plan = c("Level payments", "With balloon"),
  regular_payment = c(car_payment, regular),
  month_35_debt = c(car_schedule$closing[car_months - 1L],
                    balloon_schedule$closing[car_months - 1L]),
  final_payment = c(car_payment, tail(due, 1)),
  interest = c(car_interest, balloon_interest))
balloon_prefix <- loan_schedule(car_principal, monthly_rate,
  rep(round(regular, 2), car_months - 1L))
balloon_last_cent <- round(tail(balloon_prefix$closing, 1) * monthly_factor, 2)
balloon_rate <- uniroot(function(i)
  dated_value(due, seq_len(car_months), 0, i) - car_principal,
  c(0, 0.1), tol = 1e-14)$root
stopifnot(abs(sum(balloon_schedule$principal) - car_principal) < 1e-7,
          abs(balloon_interest + car_principal - sum(due)) < 1e-7,
          abs(tail(balloon_prefix$closing, 1) * monthly_factor -
                balloon_last_cent) <= .005,
          abs(balloon_rate - monthly_rate) < 1e-12)

## ---- vf-quarterly-payment ----
payment_quarters <- 1:4
quarterly_payment <- loan_face /
  annuity_pv_factor(quarterly_rate, length(payment_quarters))
quarterly_schedule <- loan_schedule(loan_face, quarterly_rate,
                                    rep(quarterly_payment, length(payment_quarters)))
quarterly_schedule$month <- 3L * payment_quarters
quarterly_pv <- function(i) dated_value(quarterly_payment, payment_quarters, 0, i)
quarterly_final_balance <- tail(quarterly_schedule$closing, 1)
quarterly_remaining_pv <- dated_value(quarterly_payment, payment_quarters[-1L],
                                      1L, quarterly_rate)
quarterly_tolerance <- 1e-10
single_payment_pv <- dated_value(first_loan_repayment, 12L, 0, monthly_rate)
stopifnot(abs(quarterly_final_balance) < quarterly_tolerance,
          abs(single_payment_pv - loan_face) < quarterly_tolerance,
          abs(sum(quarterly_schedule$principal) - loan_face) < quarterly_tolerance,
          abs(quarterly_pv(quarterly_rate) - loan_face) < quarterly_tolerance,
          abs(quarterly_remaining_pv - quarterly_schedule$closing[1L]) <
            quarterly_tolerance)

## ---- vf-quarterly-implied-rate ----
trial_rates <- c(0.02, 0.04)
trial_values <- vapply(trial_rates, quarterly_pv, numeric(1))
stopifnot(trial_values[1] > loan_face, trial_values[2] < loan_face)
rate_from_proceeds <- function(proceeds, payment = quarterly_payment) {
  uniroot(function(i) dated_value(payment, payment_quarters, 0, i) - proceeds,
          interval = trial_rates, tol = 1e-13)$root
}
implied_quarterly_rate <- rate_from_proceeds(loan_face)
quarterly_annual_cost <- (1 + implied_quarterly_rate)^4 - 1
stopifnot(abs(implied_quarterly_rate - quarterly_rate) < quarterly_tolerance,
          abs(quarterly_pv(implied_quarterly_rate) - loan_face) < quarterly_tolerance,
          abs(quarterly_annual_cost - (monthly_factor^12 - 1)) < quarterly_tolerance)

## ---- vf-quarterly-fee ----
quarterly_net_proceeds <- loan_face - loan_upfront_fee
quarterly_cost_with_fee <- rate_from_proceeds(quarterly_net_proceeds)
quarterly_annual_with_fee <- (1 + quarterly_cost_with_fee)^4 - 1
stopifnot(abs(quarterly_pv(quarterly_cost_with_fee) - quarterly_net_proceeds) <
            quarterly_tolerance,
          quarterly_cost_with_fee > implied_quarterly_rate)

## ---- vf-quarterly-comparison ----
second_quarterly_rate <- (1 + annual_rate)^(1 / 4) - 1
second_quarterly_payment <- loan_face /
  annuity_pv_factor(second_quarterly_rate, length(payment_quarters))
proceeds_at_indifference <- dated_value(second_quarterly_payment,
                                        payment_quarters, 0, quarterly_rate)
indifference_fee <- loan_face - proceeds_at_indifference
rate_at_indifference <- rate_from_proceeds(proceeds_at_indifference,
                                          second_quarterly_payment)
comparison_fees <- c(0.20, 0.21)
cost_at_comparison_fees <- vapply(loan_face - comparison_fees, rate_from_proceeds,
                                numeric(1), payment = second_quarterly_payment)
stopifnot(second_quarterly_payment < quarterly_payment,
          abs(dated_value(second_quarterly_payment, payment_quarters, 0,
                          second_quarterly_rate) - loan_face) < quarterly_tolerance,
          abs(rate_at_indifference - implied_quarterly_rate) < quarterly_tolerance,
          abs((1 + rate_at_indifference)^4 - 1 - quarterly_annual_cost) <
            quarterly_tolerance,
          comparison_fees[1L] < indifference_fee,
          indifference_fee < comparison_fees[2L],
          cost_at_comparison_fees[1L] < implied_quarterly_rate,
          cost_at_comparison_fees[2L] > implied_quarterly_rate)

## ---- vf-quarterly-prepayment ----
reserve_rate <- 0.02
payoff_quote <- quarterly_schedule$closing[1L]
payoff_ceiling <- dated_value(quarterly_payment, payment_quarters[-1L],
                              1L, reserve_rate)
payoff_gain <- payoff_ceiling - payoff_quote

## ---- vf-bond-cash ----
bond <- list(valuation_date = as.Date("2025-12-31"), price = 97.50,
             principal = 100, coupon = 5, years = 1:3)
cash <- rep(bond$coupon, length(bond$years))
cash[length(cash)] <- cash[length(cash)] + bond$principal

## ---- vf-yield ----
bond_price <- function(y) sum(cash / (1 + y)^bond$years)
residual <- function(y) bond_price(y) - bond$price
yield <- uniroot(residual, c(0, 0.20), tol = 1e-12)$root

n <- length(cash)
coupon_value <- bond$coupon * annuity_pv_factor(yield, n)
principal_value <- bond$principal / (1 + yield)^n
price_tolerance <- 1e-8  # USD per 100 of principal
stopifnot(abs(residual(yield)) < price_tolerance,
          abs(coupon_value + principal_value - bond_price(yield)) < price_tolerance,
          abs(bond_price(0) - bond$coupon * annuity_pv_factor(0, n) -
              bond$principal) < price_tolerance)
round(c(yield_pct = 100 * yield, coupons_usd = coupon_value,
        principal_usd = principal_value, price_usd = bond_price(yield)), 6)

## ---- vf-bond-wealth ----
reinvestment_rate <- 0.05
horizon <- max(bond$years)
terminal_wealth <- sum(cash * (1 + reinvestment_rate)^(horizon - bond$years))
wealth_return <- (terminal_wealth / bond$price)^(1 / horizon) - 1

## ---- vf-bond-between ----
previous_coupon <- bond$valuation_date
coupon_dates <- seq(previous_coupon, by = "year", length.out = n + 1L)[-1L]
trade_settlement <- as.Date("2026-06-30")
clean_quote <- 97.50
elapsed_days <- as.numeric(trade_settlement - previous_coupon)
coupon_days <- as.numeric(coupon_dates[1] - previous_coupon)
stopifnot(elapsed_days > 0, elapsed_days < coupon_days)
fraction_earned <- elapsed_days / coupon_days
accrued <- bond$coupon * fraction_earned
invoice <- clean_quote + accrued
times_left <- bond$years - fraction_earned
invoice_pv <- function(y) dated_value(cash, times_left, 0, y)
between_yield <- uniroot(function(y) invoice_pv(y) - invoice,
                         c(0, 0.20), tol = 1e-13)$root
stopifnot(abs(invoice_pv(between_yield) - invoice) < price_tolerance)

## ---- vf-bond-invoice-audit ----
clean_only_yield <- uniroot(function(y) invoice_pv(y) - clean_quote,
                           c(0, 0.20), tol = 1e-13)$root
between_payments <- data.frame(settlement = trade_settlement,
  payment_date = coupon_dates, annual_periods = times_left, amount = cash,
  value_at_settlement = cash / (1 + between_yield)^times_left)
stopifnot(abs(sum(between_payments$value_at_settlement) - invoice) < price_tolerance,
          abs(bond_price(between_yield) * (1 + between_yield)^fraction_earned -
              invoice) < price_tolerance,
          abs(invoice - invoice_pv(clean_only_yield) - accrued) < price_tolerance,
          clean_only_yield > between_yield)

## ---- vf-spot ----
spot <- c(0.04, 0.05, 0.055)
discount_factors <- 1 / (1 + spot)^bond$years
reference_value <- sum(cash * discount_factors)
round(reference_value, 4)

## ---- vf-bond-decision ----
curve_value <- function(shift) sum(cash / (1 + spot + shift)^bond$years)
fee_limit <- reference_value - bond$price
fee <- 0.40
shift_limit <- function(cost) {
  target <- bond$price + cost
  bracket <- if (curve_value(0) >= target) c(0, 0.02) else c(-.2, 0)
  uniroot(function(shift) curve_value(shift) - target,
          bracket, extendInt = "downX", tol = 1e-12)$root
}
shift_without_fee <- shift_limit(0)
shift_with_fee <- shift_limit(fee)
shift_bp <- c(0, 25, 50)
shifted_value <- vapply(shift_bp / 10000, curve_value, numeric(1))
bond_decision <- data.frame(shift_bp, value = shifted_value,
                            net = shifted_value - bond$price - fee)
stopifnot(abs(curve_value(shift_with_fee) - bond$price - fee) < price_tolerance,
          abs(curve_value(shift_without_fee) - bond$price) < price_tolerance)

## ---- vf-bond-repricing ----
comparison_shift <- shift_bp[2] / 10000
base_payment_values <- cash * discount_factors
shifted_payment_values <- cash / (1 + spot + comparison_shift)^bond$years
payment_repricing <- data.frame(year = bond$years, base = base_payment_values,
                                shifted = shifted_payment_values,
                                decline = base_payment_values - shifted_payment_values)
stopifnot(abs(sum(payment_repricing$decline) -
              (reference_value - curve_value(comparison_shift))) < price_tolerance)

## ---- vf-spot-maturity-shifts ----
maturity_shift <- 50 / 10000
maturity_values <- c(`Year 1` = curve_value(c(maturity_shift, 0, 0)),
                     `Year 3` = curve_value(c(0, 0, maturity_shift)))
purchase_outlay <- bond$price + fee
maturity_margins <- maturity_values - purchase_outlay
bond_curve_comparison <- data.frame(
  change = c("Base curve", paste0("+", shift_bp[-1L], " bp, all maturities"),
    paste0("+", 10000 * maturity_shift, " bp, ", tolower(names(maturity_values)), " only")),
  value = c(bond_decision$value, unname(maturity_values)),
  net = c(bond_decision$net, unname(maturity_margins)))

## ---- vf-maturity-per-dollar ----
per_dollar_decline <- (reference_value - maturity_values) / cash[c(1, 3)]

## ---- vf-market-spot ----
treasury_row <- read.csv(file.path(vf_module_dir, "data", "treasury-zero-2025-12-31.csv"))
settlement_date <- as.Date(treasury_row$Date)
stopifnot(length(settlement_date) == 1L, settlement_date == as.Date("2025-12-31"))
payment_dates <- seq.Date(settlement_date, by = "year", length.out = length(cash) + 1L)[-1L]
treasury_spot <- unlist(treasury_row[sprintf("SVENY%02d", bond$years)], use.names = FALSE) / 100
stopifnot(length(treasury_spot) == length(cash), all(is.finite(treasury_spot)))
treasury_factors <- exp(-treasury_spot * bond$years)
treasury_payments <- data.frame(payment_date = payment_dates,
  years = bond$years, payment = cash, continuous_spot_rate = treasury_spot,
  annual_effective_spot_rate = expm1(treasury_spot),
  discount_factor = treasury_factors, present_value = cash * treasury_factors)
treasury_reference <- sum(treasury_payments$present_value)
treasury_ceiling <- treasury_reference - fee
treasury_purchase_margin <- treasury_ceiling - bond$price

## ---- vf-spot-forward ----
forward_year2 <- (1 + spot[2L])^2 / (1 + spot[1L]) - 1
offer_break_even <- (received_from_seller[2L] / paid_to_seller[2L])^(1 / revised_years) - 1
stopifnot(abs((1 + forward_year2) - discount_factors[1L] / discount_factors[2L]) <
            price_tolerance,
          abs(paid_to_seller[2L] * (1 + offer_break_even)^revised_years -
                received_from_seller[2L]) < price_tolerance)

## ---- vf-states ----
state_price <- c(Good = 0.40, Bad = 0.55)
state_prob <- c(Good = 0.50, Bad = 0.50)
state_cash <- rbind("Pays in good state" = c(100, 0),
                    "Pays in bad state" = c(0, 100),
                    "Pays in either state" = c(100, 100))
colnames(state_cash) <- names(state_prob)
state_expected <- drop(state_cash %*% state_prob)
state_value <- drop(state_cash %*% state_price)

## ---- vf-credit-bond ----
safe_discount <- sum(state_price)
credit_cash <- c(Good = 100, Bad = 60)
credit_quote <- 78
recovery <- credit_cash[["Bad"]]
cash_gap <- credit_cash[["Good"]] - recovery
implied_good <- credit_weight(credit_quote, safe_discount,
                              credit_cash[["Good"]], recovery)
implied_prob <- c(Good = implied_good, Bad = 1 - implied_good)
independent_prob <- state_price / safe_discount
credit_repriced <- if (cash_gap == 0) safe_discount * recovery else
  safe_discount * sum(implied_prob * credit_cash)
credit_reference <- sum(state_price * credit_cash)
recovery_at_quote <- (credit_quote - state_price[["Good"]] *
                      credit_cash[["Good"]]) / state_price[["Bad"]]
safe_component <- recovery * safe_discount
good_component <- cash_gap * state_price[["Good"]]
implied_state_price <- safe_discount * implied_prob
stopifnot(cash_gap == 0 || all(implied_prob >= 0 & implied_prob <= 1),
          abs(credit_repriced - credit_quote) < price_tolerance,
          abs(safe_component + good_component - credit_reference) < price_tolerance)

## ---- vf-machine ----
year <- 0:4
keep <- c(0, rep(-60000, 4))
gross_savings <- c(25000, 28000, 30000, 32000)
installation_cost <- 80000
base_maintenance <- 1000
replace <- c(-installation_cost, keep[-1] + gross_savings - base_maintenance)
incremental <- replace - keep
project_rate <- 0.10
discounted <- incremental / (1 + project_rate)^year
maximum_price <- sum(discounted[year > 0])
npv <- sum(discounted)

## ---- vf-machine-break-even-rate ----
replacement_npv_at <- function(k) dated_value(incremental, year, 0, k)
project_break_even_rate <- uniroot(replacement_npv_at, c(project_rate, 0.20),
                                  tol = 1e-13)$root
stopifnot(abs(replacement_npv_at(project_break_even_rate)) < price_tolerance)

## ---- vf-machine-scale ----
retrofit_price <- 38000
retrofit <- c(-retrofit_price, gross_savings / 2 - base_maintenance / 2)
alternatives <- rbind(Retrofit = retrofit, Replacement = incremental,
                      Difference = incremental - retrofit)
npvs_at <- function(k) apply(alternatives, 1, dated_value,
                             dates = year, at = 0, i = k)
irrs <- apply(alternatives, 1, function(flows)
  uniroot(function(k) dated_value(flows, year, 0, k),
          c(0, 0.20), tol = 1e-13)$root)
machine_scale <- data.frame(plan = rownames(alternatives),
  outlay = -alternatives[, 1], irr = irrs,
  npv = npvs_at(project_rate), npv_at_12 = npvs_at(0.12), row.names = NULL)
stopifnot(abs(machine_scale$npv[2] - machine_scale$npv[1] -
              machine_scale$npv[3]) < price_tolerance)

## ---- vf-machine-scale-audit ----
crossing <- npvs_at(irrs[3])
matching_price <- maximum_price - machine_scale$npv[1]
stopifnot(abs(irrs[2] - project_break_even_rate) < 1e-12,
          abs(crossing[2] - crossing[1]) < price_tolerance,
          abs(crossing[3]) < price_tolerance,
          abs(machine_scale$npv[2] - npv) < price_tolerance,
          abs(matching_price - installation_cost - machine_scale$npv[3]) <
            price_tolerance)

## ---- vf-machine-decision ----
machine_factors <- 1 / (1 + project_rate)^year[-1]
maintenance_factor <- sum(machine_factors)
gross_value <- sum(gross_savings * machine_factors)
maintenance_limit <- (gross_value - installation_cost) / maintenance_factor
savings_cutoff <- npv / gross_value
maintenance <- c(base_maintenance, 3000, 4000, base_maintenance)
savings_share <- c(1, 1, 1, 0.90)
machine_ceiling <- savings_share * gross_value - maintenance * maintenance_factor
installation_bids <- vf_installation_bids(machine_ceiling, maintenance,
                                         savings_share, gross_savings, machine_factors)
machine_decision <- data.frame(maintenance, savings_share,
                               ceiling = machine_ceiling, max_bid = installation_bids$amount,
                               net = machine_ceiling - installation_cost)
stopifnot(abs(machine_decision$net[1] - npv) < price_tolerance)

## ---- vf-machine-joint ----
lower_share <- 0.95
higher_maintenance <- 2000
machine_joint <- data.frame(
  scenario = c("Base case", "Lower savings", "Higher maintenance", "Both changes"),
  savings_share = c(1, lower_share, 1, lower_share),
  maintenance = c(base_maintenance, base_maintenance,
                  higher_maintenance, higher_maintenance)
)
machine_joint$net <- with(machine_joint,
  savings_share * gross_value - maintenance * maintenance_factor - installation_cost)
minimum_share <- (installation_cost + higher_maintenance * maintenance_factor) /
  gross_value
break_even_net <- minimum_share * gross_value -
  higher_maintenance * maintenance_factor - installation_cost
stopifnot(abs(machine_joint$net[1] - machine_decision$net[1]) < price_tolerance,
          abs(break_even_net) < price_tolerance)

## ---- vf-machine-negotiation ----
revised_ceiling <- installation_cost + tail(machine_joint$net, 1)
revised_installation_quote <- 79000
revised_margin <- revised_ceiling - revised_installation_quote
maintenance_frontier <- function(share) {
  (share * gross_value - installation_cost) / maintenance_factor
}
stopifnot(abs(maintenance_frontier(minimum_share) - higher_maintenance) <
            price_tolerance)

## ---- vf-revised-quote-audit ----
stress_share <- lower_share - .005
extra_service <- 130
quote_checks <- data.frame(
  share = c(lower_share, stress_share, lower_share),
  annual_service = c(higher_maintenance, higher_maintenance, higher_maintenance + extra_service))
quote_checks$margin <- with(quote_checks,
  share * gross_value - annual_service * maintenance_factor - revised_installation_quote)
stopifnot(abs(quote_checks$margin[1L] - revised_margin) < price_tolerance)

## ---- vf-machine-rebuild ----
# Same output and energy estimates as vf-machine. All amounts are USD.
# The tax bases run down to zero over the remaining four years.
replacement_cash_flows <- function(new_resale = 6000, old_resale = 2000,
                                   parts = 12000, old_basis = 4000,
                                   tax_rate = 0.25, common_cash = 100000,
                                   rate = project_rate,
                                   new_bills = c(35000, 32000, 30000, 28000)) {
  years <- year[-1]
  n <- length(years)
  inputs <- list(new_resale, old_resale, parts, old_basis, tax_rate, common_cash, rate)
  stopifnot(all(lengths(inputs) == 1), all(is.finite(unlist(inputs))),
            length(new_bills) == n, all(is.finite(new_bills)),
            min(new_resale, old_resale, parts, old_basis, tax_rate, new_bills) >= 0,
            tax_rate <= 1, rate > -1)
  # Tax paid each year. Common receipts less common cash costs are taxable.
  operations <- function(choice, electricity, service, basis) {
    before_dep <- common_cash - electricity - service
    depreciation <- basis / n
    taxable <- before_dep - depreciation
    stopifnot(all(taxable >= 0))  # no loss carryforwards in this example
    tax <- tax_rate * taxable
    data.frame(choice, year = years, common_cash, electricity, service,
               before_dep, depreciation, taxable, tax,
               operating_cash = before_dep - tax)
  }
  old <- operations("Keep", -keep[-1], 0, old_basis)
  new <- operations("Replace", new_bills, base_maintenance, installation_cost)
  operating <- rbind(old, new)
  energy_saved <- old$electricity - new$electricity

  # At installation the old machine sells for its basis if replaced.
  # At the final date sell only the machine still in use, at zero basis.
  # The parts supplier buys back the separate, unused stock at cost.
  final <- function(x) c(rep(0, n), x)
  keep_sale <- final(old_resale * (1 - tax_rate))
  replace_sale <- final(new_resale * (1 - tax_rate))
  replace_sale[1] <- old_basis
  equipment <- c(-installation_cost, rep(0, n))
  inventory <- c(rep(parts, n), 0)
  inventory_cash <- -diff(c(0, inventory))
  keep_cash <- c(0, old$operating_cash) + keep_sale
  replace_cash <- c(0, new$operating_cash) + equipment + replace_sale + inventory_cash
  change <- replace_cash - keep_cash
  flows <- data.frame(year, keep_operation = c(0, old$operating_cash),
                      keep_sale, keep_cash, replace_operation = c(0, new$operating_cash),
                      equipment, replace_sale, inventory_cash, replace_cash, change,
                      pv_change = change / (1 + rate)^year)

  present <- function(x) dated_value(x, year, 0, rate)
  pv <- c(keep = present(keep_cash), replace = present(replace_cash))
  # Rebuild the first comparison from the bills at the same discount rate.
  before_tax <- c(-installation_cost, energy_saved - base_maintenance)
  bridge <- c(original = present(before_tax),
              at_installation = old_basis - parts,
              operating_taxes = present(c(0, old$tax - new$tax)),
              at_exit = present(final(parts + (new_resale - old_resale) *
                                             (1 - tax_rate))))
  total <- sum(flows$pv_change)
  stopifnot(abs(total - (pv[2] - pv[1])) < price_tolerance,
            abs(total - sum(bridge)) < price_tolerance,
            max(abs(operating$operating_cash -
                      (operating$taxable * (1 - tax_rate) +
                         operating$depreciation))) < price_tolerance)
  list(operations = operating, energy_saved = energy_saved, flows = flows,
       pv = pv, bridge = bridge, npv = total)
}
rebuilt <- replacement_cash_flows()
no_buyer <- replacement_cash_flows(new_resale = 0)
stopifnot(all(rebuilt$energy_saved == gross_savings),
          abs(rebuilt$bridge["original"] - npv) < price_tolerance,
          all(rebuilt$flows$change[1:4] == no_buyer$flows$change[1:4]),
          abs(rebuilt$npv - no_buyer$npv -
                tail(rebuilt$flows$replace_sale, 1) / (1 + project_rate)^4) <
            price_tolerance)

# Diagnostic only. Remove both inventory flows from the no-buyer case.
parts_cost_today <- with(no_buyer$flows,
  -dated_value(inventory_cash, year, 0, project_rate))
npv_omitting_parts <- with(no_buyer$flows,
  dated_value(change - inventory_cash, year, 0, project_rate))
stopifnot(abs(npv_omitting_parts - no_buyer$npv - parts_cost_today) <
            price_tolerance)

## ---- vf-continuation ----
explicit_cash <- c(8, 9, 10)
forecast_years <- seq_along(explicit_cash)
H <- length(forecast_years)
first_terminal_cash <- 12
asking_price <- 175
k_grid <- c(0.07, 0.08, 0.09)
g_grid <- c(0.01, 0.02, 0.03)
base_k <- k_grid[2]
base_g <- g_grid[2]
explicit_value <- function(k) sum(explicit_cash / (1 + k)^forecast_years)
terminal_pv <- function(k, g, first_cash = first_terminal_cash) {
  if (any(!is.finite(c(k, g))) || any(g <= -1 | k <= g))
    stop("A finite growing perpetuity here requires k > g > -1.")
  first_cash / ((k - g) * (1 + k)^H)
}

## ---- vf-continuation-hurdle ----
continuation_needed_today <- asking_price - explicit_value(base_k)
continuation_needed_at_H <- continuation_needed_today * (1 + base_k)^H

## ---- vf-continuation-grid ----
continuation_values <- t(vapply(k_grid, function(k) {
  explicit_value(k) + terminal_pv(k, g_grid)
}, numeric(length(g_grid))))
base_explicit <- explicit_value(base_k)
base_continuation <- terminal_pv(base_k, base_g)
continuation_share <- base_continuation / (base_explicit + base_continuation)
growth_limit <- base_k - first_terminal_cash /
  ((asking_price - base_explicit) * (1 + base_k)^H)
stopifnot(min(k_grid) > max(g_grid), asking_price > base_explicit,
          abs(explicit_value(base_k) + terminal_pv(base_k, growth_limit) -
              asking_price) < price_tolerance)

## ---- vf-continuation-reinvestment ----
first_continuing_profit <- 15
incremental_return <- 0.10
reinvestment_growth <- c(base_g, g_grid[1])
net_reinvestment <- first_continuing_profit * reinvestment_growth / incremental_return
distributable_cash <- first_continuing_profit - net_reinvestment
reinvestment_cases <- data.frame(
  growth = reinvestment_growth, reinvestment = net_reinvestment,
  cash = distributable_cash,
  value = base_explicit + terminal_pv(base_k, reinvestment_growth, distributable_cash))
stopifnot(abs(distributable_cash[1] - first_terminal_cash) < price_tolerance,
          abs(reinvestment_cases$value[1] - (base_explicit + base_continuation)) <
            price_tolerance)

## ---- vf-distribution-comparison ----
distribution_comparison <- data.frame(
  case = c("Base forecast", "Slower growth, fixed distribution", "Slower growth, less reinvestment"),
  growth = c(base_g, g_grid[1L], reinvestment_cases$growth[2L]),
  cash = c(first_terminal_cash, first_terminal_cash, reinvestment_cases$cash[2L]),
  value = c(base_explicit + base_continuation, continuation_values[k_grid == base_k, 1L],
    reinvestment_cases$value[2L]))
distribution_comparison$margin <- distribution_comparison$value - asking_price

## ---- vf-timing-audit ----
next_distributions <- c(first_terminal_cash, distributable_cash[2L]) *
  (1 + reinvestment_growth[2L])
one_time_value <- distribution_comparison$value[2L] +
  (distributable_cash[2L] - first_terminal_cash) / (1 + base_k)^(H + 1L)
additional_limits <- rbind(
  vf_cent_check("Monthly reserve, lower yield", required_saving[2],
    function(x) dated_value(x, seq_len(car_months), car_months, reserve_yields[2]) -
      balloon, TRUE),
  vf_cent_check("Replacement vs retrofit", matching_price,
    function(price) dated_value((incremental - retrofit)[-1], year[-1],
                                0, project_rate) - (price - retrofit_price)),
  vf_cent_check("Year 4 distribution, slower growth",
    (base_k - reinvestment_growth[2L]) * continuation_needed_at_H,
    function(x) base_explicit + terminal_pv(base_k, reinvestment_growth[2L], x) -
      asking_price, TRUE))

# Reconcile the two standing orders in cents and the two uses of year 5 profit.
budget_cents <- round(regular, 2) + additional_limits$amount[1L]
year5_profit <- first_continuing_profit + incremental_return * net_reinvestment
year5_cash <- year5_profit * (1 - reinvestment_growth / incremental_return)
stopifnot(abs(next_distributions[2] - year5_cash[2]) < price_tolerance,
          max(abs(year5_cash - distributable_cash * (1 + reinvestment_growth))) <
            price_tolerance)

## ---- vf-decision-checks ----
# Check the debt just after the last full installment in date-0 dollars.
# This also works for a payment barely above interest, when accumulating
# two large amounts for many years and subtracting them loses precision.
full_periods <- shorter_months - 1L
remaining_pv <- car_principal -
  higher_payment * annuity_pv_factor(monthly_rate, full_periods)
stopifnot(abs(remaining_pv - shorter_last / monthly_factor^shorter_months) < 1e-7,
          abs(bond$price * (1 + yield)^horizon -
              dated_value(cash, bond$years, horizon, yield)) < price_tolerance,
          abs(friday_value * (1 + order_rate_60d) - collection) < price_tolerance)

vf_cent_limits <- rbind(
  vf_cent_check("One year at 5%", 100 / 1.05, function(x) 100 - 1.05 * x),
  vf_cent_check("One year at 3%", 100 / 1.03, function(x) 100 - 1.03 * x),
  vf_cent_check("Two years", received_from_seller[2] / (1 + revised_rate)^revised_years,
    function(x) received_from_seller[2] - x * (1 + revised_rate)^revised_years),
  vf_cent_check("Deposit at year-end", saving_payment,
    function(x) dated_value(x, saving_dates, saving_years, saving_rate) - saving_goal, TRUE),
  vf_cent_check("Deposit at year-start", saving_due_payment,
    function(x) dated_value(x, saving_dates - 1, saving_years, saving_rate) - saving_goal, TRUE),
  vf_cent_check("Deferred deposit", saving_deferred_payment,
    function(x) dated_value(x, saving_deferred_dates, saving_years, saving_rate) - saving_goal, TRUE),
  vf_cent_check("Fee on quarterly loan", indifference_fee,
    function(x) loan_face - x - proceeds_at_indifference),
  vf_cent_check("Payoff in month 3", payoff_ceiling,
    function(x) dated_value(quarterly_payment, payment_quarters[-1], 1, reserve_rate) - x),
  vf_cent_check("Bond, fee at the ask", fee_limit,
    function(x) sum(cash * discount_factors) - bond$price - x),
  vf_cent_check("Bond, illustrative curve", reference_value - fee,
    function(x) sum(cash * discount_factors) - fee - x),
  vf_cent_check("Bond, parallel rise of 50 bp", curve_value(.005) - fee,
    function(x) sum(cash / (1 + spot + .005)^bond$years) - fee - x),
  vf_cent_check("Bond, Treasury curve", treasury_ceiling,
    function(x) sum(cash * treasury_factors) - fee - x),
  vf_cent_check("Year-one recovery", recovery_at_quote,
    function(x) sum(state_price * c(credit_cash[["Good"]], x)) - credit_quote, TRUE),
  installation_bids,
  vf_cent_check("Service, all savings", maintenance_limit,
    function(x) sum((gross_savings - x) * machine_factors) - installation_cost),
  vf_cent_check("Service, reduced savings", maintenance_frontier(lower_share),
    function(x) sum((lower_share * gross_savings - x) * machine_factors) - installation_cost),
  vf_cent_check("Revised installation", revised_ceiling,
    function(x) sum((lower_share * gross_savings - higher_maintenance) * machine_factors) - x),
  vf_cent_check("Business, base", base_explicit + base_continuation,
    function(x) explicit_value(base_k) + terminal_pv(base_k, base_g) - x))

# Compare the lender's accumulation with the single-payment loan and
# the saver's year-end deposits with the retirement goal, at their own dates.
stopifnot(abs(dated_value(quarterly_payment, payment_quarters, 4,
                           quarterly_rate) - first_loan_repayment) < 1e-9,
          abs(saving_payment * sum((1 + saving_rate)^(saving_years -
              saving_dates)) - saving_goal) < 1e-7)

# Change only the timing of part of the invoice. One period is 60 days.
deposit <- 3
order_timing <- data.frame(today = c(0, deposit),
                           at_collection = collection - c(0, deposit))
order_timing$value <- with(order_timing,
  today + at_collection / (1 + order_rate_60d))
stopifnot(abs(diff(order_timing$value) -
              deposit * order_rate_60d / (1 + order_rate_60d)) < price_tolerance)

# Month 32 is immediately AFTER that month's payment. An early settlement
# retires the outstanding principal with no penalty in this illustration.
month32 <- 32L
remaining <- car_months - month32
balance32 <- function(plan) {
  next_month <- plan$month > month32
  pv <- dated_value(plan$payment[next_month], plan$month[next_month],
                    month32, monthly_rate)
  balance <- if (any(next_month)) plan$closing[month32] else 0
  stopifnot(abs(pv - balance) < 1e-7)
  balance
}
car_exit <- data.frame(schedule = c("Accelerated", "Level", "Balloon"),
  balance = vapply(list(shorter_schedule, car_schedule, balloon_schedule),
                   balance32, numeric(1)))
refinance_comparison <- function(new_rate = .005, opportunity = .005, charge = 500) {
  # The new advance pays off the old loan. The borrower pays the charge separately.
  old <- car_schedule$closing[month32]
  payment <- old / annuity_pv_factor(new_rate, remaining)
  reduction <- car_payment - payment
  value <- reduction * annuity_pv_factor(opportunity, remaining)
  stopifnot(abs(value - dated_value(reduction, seq_len(remaining), 0,
                                     opportunity)) < 1e-7)
  fee <- vf_cent_check("Switching charge", value, function(x) value - x)
  data.frame(old, new_rate, opportunity, payment, reduction,
             value, charge, net_at_switch = value - charge,
             max_charge = fee$amount, next_margin = fee$adjacent_margin)
}
switch_at_32 <- refinance_comparison()

## ---- vf-policy-comparison ----
policy_cash <- rbind(Stable = c(Good = 100, Bad = 100),
                     Risky = c(Good = 140, Bad = 60))
# Use the same states for all claims. The price rule is an additional
# assumption relative to the operating decision in Financial Management.
policy_values <- function(prices = state_price, probabilities = state_prob,
                          face = 80, assets = policy_cash) {
  stopifnot(is.matrix(assets), ncol(assets) == 2L,
            setequal(colnames(assets), c("Good", "Bad")),
            !is.null(rownames(assets)), all(is.finite(assets)), all(assets >= 0),
            setequal(names(prices), c("Good", "Bad")),
            setequal(names(probabilities), c("Good", "Bad")),
            length(prices) == 2L, length(probabilities) == 2L,
            all(is.finite(c(prices, probabilities, face))), all(prices >= 0),
            all(probabilities >= 0), abs(sum(probabilities) - 1) < 1e-12,
            length(face) == 1L, face >= 0)
  debt <- pmin(assets, face)
  equity <- pmax(assets - face, 0)
  quote <- function(x) drop(x %*% prices[colnames(x)])
  stopifnot(all(assets == debt + equity),
            max(abs(quote(assets) - quote(debt) - quote(equity))) < 1e-10)
  data.frame(policy = rownames(assets), expected_assets =
    drop(assets %*% probabilities[colnames(assets)]),
    assets = quote(assets), debt = quote(debt), equity = quote(equity),
    row.names = NULL)
}
priced_policies <- policy_values()

# Keep state prices and probabilities fixed. Switch the two sales receipts.
matched_cash <- rbind(policy_cash, Reversed = unname(rev(policy_cash["Risky", ])))
state_match <- data.frame(policy_values(assets = matched_cash),
                          matched_cash, row.names = NULL)
