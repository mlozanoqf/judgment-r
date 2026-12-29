# Calculations for the financing examples. Rates are annual decimals.
## ---- cs-equity-payoffs ----
financing_equity_payoffs <- function() {
  asset <- 100
  scenarios <- expand.grid(asset_end = c(90, 120), debt = c(0, 40))
  transform(scenarios,
    equity_initial = asset - debt,
    debt_payment = debt * 1.05,
    equity_end = asset_end - debt * 1.05,
    asset_return = asset_end / asset - 1,
    equity_return = (asset_end - debt * 1.05) / (asset - debt) - 1)
}

financing_bond_price <- function(cash_flows, periods, y, frequency = 2L) {
  stopifnot(length(cash_flows) == length(periods), all(cash_flows > 0),
    all(periods > 0), all(diff(periods) > 0), frequency > 0, y > -frequency)
  sum(cash_flows / (1 + y / frequency)^periods)
}

financing_bond_yield <- function(price, annual_coupon, years, payments = 2L) {
  n <- years * payments
  stopifnot(n >= 1, n == as.integer(n), price > 0, annual_coupon > 0)
  flows <- rep(100 * annual_coupon / payments, n)
  flows[n] <- flows[n] + 100
  yield <- function(y) financing_bond_price(flows, seq_len(n), y, payments) - price
  uniroot(yield, interval = c(-.5, 1), extendInt = "downX", tol = 1e-13)$root
}

financing_annual_effective <- function(nominal, periods = 2L) {
  (1 + nominal / periods)^periods - 1
}

financing_market_rates <- function(treasury_yield, spread = .01, premium = .05, tax = .25) {
  list(risk_free = financing_annual_effective(treasury_yield),
    debt_cost = financing_annual_effective(treasury_yield + spread),
    equity_premium = premium, tax_shield = tax)
}

financing_wacc <- function(debt_weight, beta, risk_free, equity_premium, debt_cost, tax_shield) {
  stopifnot(all(is.finite(c(debt_weight, beta, risk_free, equity_premium, debt_cost, tax_shield))),
    0 <= debt_weight, debt_weight < 1, 0 <= tax_shield, tax_shield <= 1,
    debt_cost >= 0, equity_premium > 0)
  equity_cost <- risk_free + equity_premium * beta
  after_tax_debt <- debt_cost * (1 - tax_shield)
  data.frame(beta, equity_cost, debt_cost, tax_shield,
    wacc = (1 - debt_weight) * equity_cost + debt_weight * after_tax_debt)
}

financing_project <- function(rate, annual_cash = 15, investment = 100, years = 10L) {
  stopifnot(all(rate > -1), years > 0, investment > 0, annual_cash > 0)
  factor <- vapply(rate, function(r) sum((1 + r)^(-seq_len(years))), numeric(1))
  data.frame(rate, present_value = annual_cash * factor,
    npv = annual_cash * factor - investment, break_even_cash = investment / factor)
}

## ---- cs-rate-choice ----
# Apply two rates to identical operating cash. The debt row illustrates
# a mistake and is excluded from the committee's comparison of WACCs.
financing_rate_check <- function(debt_cost, wacc, annual_cash = 15,
                                 investment = 100, years = 10L) {
  stopifnot(length(debt_cost) == 1L, length(wacc) == 1L,
            length(annual_cash) == 1L, length(investment) == 1L,
            length(years) == 1L, all(is.finite(c(debt_cost, wacc,
              annual_cash, investment, years))), years >= 1, years == floor(years))
  value <- function(r) financing_project(r, annual_cash, investment, years)
  comparison <- value(c(debt_cost, wacc))
  # The first payment alone covers the outlay at the lower end.
  # At the upper end even an infinite series would only break even.
  ratio <- annual_cash / investment
  irr <- uniroot(function(r) value(r)$npv, c(ratio / 2 - 1, ratio),
                 tol = 1e-12)$root
  stopifnot(abs(value(irr)$npv) < 1e-8)
  data.frame(basis = c("Debt cost (misapplied)", "Conditional WACC"),
             comparison, irr)
}

## ---- cs-project-hurdle ----
financing_project_screen <- function(company_rates, sector_rate) {
  data.frame(basis = c(paste("Microsoft", tolower(company_rates$point)), "Sector proxy"),
    financing_project(c(company_rates$wacc, sector_rate)))
}

## ---- cs-permanent-debt ----
financing_mm <- function() {
  fcff <- 40
  k_unlevered <- .09
  k_debt <- .04
  tax <- .25
  debt <- c(0, 60, 100)
  value <- fcff / k_unlevered + tax * debt
  equity <- value - debt
  debt_weight <- debt / value
  equity_cost <- k_unlevered + (k_unlevered - k_debt) * (1 - tax) * debt / equity
  data.frame(debt, value, equity, debt_weight, equity_cost,
    wacc = (1 - debt_weight) * equity_cost + debt_weight * k_debt * (1 - tax),
    cash_flow_yield = fcff / value)
}

## ---- cs-funding ----
financing_investment <- function() {
  investment <- 100
  annual_project_cash <- 17
  unlevered_rate <- .10
  shield_rate <- .05
  tax <- .25
  opening_cash <- 55
  cash_floor <- 15
  terms <- data.frame(debt = c(0, 40, 60, 100),
    coupon = c(0, .045, .048, .055),
    fee_pct = c(0, .005, .0075, .010))
  terms$equity <- investment - terms$debt
  terms$fee <- terms$debt * terms$fee_pct
  terms$cash_at_issue <- opening_cash + terms$debt + terms$equity - investment - terms$fee
  stopifnot(all(terms$equity >= 0), all(terms$debt + terms$equity == investment))

  operations <- data.frame(case = rep(c("base", "stress"), each = 3L),
    year = rep(1:3, 2L),
    existing_cash = c(rep(23, 3L), 12, 16, 20),
    project_cash = c(rep(annual_project_cash, 3L), 6, 10, 12),
    taxable_operating_income = c(rep(55, 3L), 10, 20, 30))
  unlevered <- financing_project(unlevered_rate, annual_project_cash, investment, years = 10L)
  cash_schedule <- function(offer, case) {
    path <- operations[operations$case == case, ]
    interest <- offer$debt * offer$coupon
    principal <- (path$year == max(path$year)) * offer$debt
    operating_cash <- path$existing_cash + path$project_cash
    shield <- tax * pmin(interest, pmax(path$taxable_operating_income, 0))
    cash_change <- operating_cash - interest + shield - principal
    data.frame(debt = offer$debt, path, operating_cash, interest, shield, principal,
      cash_change, end_cash = offer$cash_at_issue + cumsum(cash_change),
      row.names = NULL)
  }
  timelines <- lapply(seq_len(nrow(terms)), function(i) {
    paths <- lapply(c("base", "stress"), function(case) cash_schedule(terms[i, ], case))
    names(paths) <- c("base", "stress")
    paths
  })
  summary <- do.call(rbind, lapply(seq_len(nrow(terms)), function(i) {
    offer <- terms[i, ]
    base <- timelines[[i]]$base
    stress <- timelines[[i]]$stress
    pv_shields <- sum(base$shield / (1 + shield_rate)^base$year)
    financing_pv <- pv_shields - offer$fee
    cash_without_shields <- stress$end_cash - cumsum(stress$shield)
    base_min <- min(offer$cash_at_issue, base$end_cash)
    data.frame(offer, pv_shields, financing_pv, apv = unlevered$npv + financing_pv,
      base_cash_at_maturity = tail(base$end_cash, 1L),
      stress_cash_at_maturity = tail(stress$end_cash, 1L),
      stress_cash_without_shield = tail(cash_without_shields, 1L),
      passes_cash_floor = min(base_min, stress$end_cash) >= cash_floor,
      passes_without_stress_shield = min(base_min, cash_without_shields) >= cash_floor)
  }))
  list(operations = operations, unlevered = unlevered, summary = summary,
    timeline = do.call(rbind, lapply(timelines, function(x) rbind(x$base, x$stress))),
    opening_cash = opening_cash, cash_floor = cash_floor, investment = investment)
}

## ---- cs-follow-on ----
financing_follow_on <- function(funding, year1_cash = NULL, increment = .01) {
  # All amounts in USD millions. NULL replays the two complete budgets.
  # At the decision date supply ONE observed balance for both future paths.
  path <- subset(funding$timeline, debt == funding$investment)
  maturity <- subset(path, year == 3L)
  stopifnot(identical(maturity$case, c("base", "stress")),
    identical(path$year, rep(1:3, 2)), length(increment) == 1L,
    is.finite(increment), increment > 0)
  if (is.null(year1_cash)) {
    year1_cash <- path$end_cash[path$year == 1L]
  } else {
    stopifnot(length(year1_cash) == 1L, is.finite(year1_cash))
    year1_cash <- rep(year1_cash, 2L)
  }
  year2_cash <- year1_cash + path$cash_change[path$year == 2L]
  investment <- 30
  project_rate <- 0.10
  lending_rate <- 0.05
  years <- 2L
  revised_cost <- 35
  project_cash <- c(75, 5)
  project_pv <- mean(project_cash) / (1 + project_rate)^years
  original_due <- maturity$principal + maturity$interest
  cash_before_debt <- year2_cash + maturity$operating_cash + maturity$shield
  factor <- (1 + lending_rate)^years
  senior_due <- investment * factor
  cash_for_original <- cash_before_debt + project_cash - senior_due
  scenarios <- data.frame(case = c("Base", "Stress"), cash_before_debt,
    project_cash, new_debt_due = senior_due,
    cash_for_original, original_debt_due = original_due,
    net_due_date_cash = cash_for_original - original_due, year1_cash, year2_cash)
  # The new debt plus equity covers the outlay, with no year 2 payment.
  # A smaller senior draw cannot cure a shortfall before maturity.
  floor_cash <- funding$cash_floor
  before_new_payment <- cash_before_debt + project_cash - original_due
  # Recognize equality despite binary roundoff when subtracting large balances.
  # This is a few machine units at the scale of the cash flows, not a budget waiver.
  tol <- 32 * .Machine$double.eps * max(1, abs(cash_before_debt), original_due,
                                       senior_due, abs(floor_cash))
  stopifnot(increment > 2 * tol)
  snap <- function(x, boundary) if (abs(x - boundary) <= tol) boundary else x
  reserve_needed <- max(0, snap(floor_cash - min(scenarios$net_due_date_cash), 0))
  available <- snap(min(before_new_payment) - floor_cash, 0)
  feasible <- snap(min(year1_cash, year2_cash), floor_cash) >= floor_cash && available >= 0
  max_senior_debt <- executable_debt <- minimum_cash <- next_cash <- NA_real_
  if (feasible) {
    max_senior_debt <- min(investment, snap(available / factor, investment))
    units <- floor(max_senior_debt / increment)
    draw <- function(n) snap(n * increment, investment)
    cash_after <- function(n) snap(min(before_new_payment) - draw(n) * factor, floor_cash)
    fits <- function(n) draw(n) <= investment && cash_after(n) >= floor_cash
    # Test both the reserve and the outlay cap on the proposed draw and its neighbor.
    if (!fits(units)) units <- units - 1
    if (fits(units + 1)) units <- units + 1
    executable_debt <- draw(units)
    minimum_cash <- cash_after(units)
    next_cash <- cash_after(units + 1)
    stopifnot(units >= 0, fits(units), !fits(units + 1))
  }

  decisions <- data.frame(investment, project_rate, lending_rate, project_pv,
    operating_npv = project_pv - investment, revised_cost,
    revised_npv = project_pv - revised_cost, reserve_needed,
    max_senior_debt, min_equity = investment - max_senior_debt,
    feasible, increment, executable_debt, equity_needed = investment - executable_debt,
    minimum_maturity_cash = minimum_cash, next_maturity_cash = next_cash)
  list(scenarios = scenarios, decisions = decisions)
}

## ---- cs-bond-rates ----
financing_issue_rates <- function(terms) {
  settlement <- as.Date(terms$issue_settlement_date)
  maturity <- as.Date(terms$maturity_date)
  years <- as.integer(format(maturity, "%Y")) - as.integer(format(settlement, "%Y"))
  stopifnot(nrow(terms) == 1L, format(maturity, "%m-%d") == format(settlement, "%m-%d"),
    abs(terms$price_public_per_100 - terms$underwriting_per_100 -
      terms$proceeds_before_other_expenses_per_100) < 1e-10)
  amount <- c(terms$price_public_per_100, terms$proceeds_before_other_expenses_per_100)
  yield <- vapply(amount, financing_bond_yield, numeric(1), terms$coupon_annual_decimal,
    years, terms$payments_per_year)
  stopifnot(round(yield[1], 5) == terms$reoffer_yield_annual_nominal_decimal)
  data.frame(basis = c("Public offering price", "Issuer net of underwriting"), amount,
    yield, annual_effective = financing_annual_effective(yield, terms$payments_per_year))
}

## ---- cs-capital-claims ----
financing_capital <- function(balance) {
  market_equity <- balance$price_usd * balance$shares_outstanding / 1e6
  debt_basis <- balance$senior_notes_fair_musd + balance$other_debt_proxy_musd +
    balance$finance_lease_musd
  stopifnot(all(market_equity > 0), all(debt_basis > 0),
    all(balance$filing_date <= balance$price_date),
    all(balance$shares_date <= balance$filing_date),
    max(abs(debt_basis - balance$wacc_debt_proxy_musd)) < 1e-6)
  data.frame(ticker = balance$ticker, market_equity, debt_basis,
    book_equity = balance$equity_book_parent_musd,
    debt_weight = debt_basis / (market_equity + debt_basis),
    specific_lease = balance$finance_lease_musd, row.names = balance$ticker)
}

## ---- cs-beta-screen ----
financing_screen <- function(reference, capital, assumptions) {
  do.call(rbind, lapply(names(reference$estimates), function(ticker) {
    estimate <- reference$estimates[[ticker]]
    wacc_width <- (1 - capital[ticker, "debt_weight"]) * assumptions$equity_premium *
      (estimate$full$hc3[["upper"]] - estimate$full$hc3[["lower"]])
    hc3 <- function(fit, key) unname(fit$hc3[[key]])
    data.frame(ticker,
      beta_60 = hc3(estimate$full, "estimate"), se_60 = hc3(estimate$full, "se"),
      low_60 = hc3(estimate$full, "lower"), high_60 = hc3(estimate$full, "upper"),
      beta_36 = hc3(estimate$recent, "estimate"), se_36 = hc3(estimate$recent, "se"),
      low_36 = hc3(estimate$recent, "lower"), high_36 = hc3(estimate$recent, "upper"),
      wacc_width)
  }))
}

# Smallest annual operating receipt on the planning grid, in USD millions.
# Revalue the two adjacent amounts at the same ten year-end dates.
financing_cash_grid <- function(project_screen, step = .01) {
  x <- project_screen
  stopifnot(length(step) == 1L, is.finite(step), step > 0,
            all(is.finite(x$break_even_cash)), all(x$break_even_cash > 0))
  units <- x$break_even_cash / step
  nearest <- round(units)
  exact <- abs(units - nearest) <= 32 * .Machine$double.eps * pmax(1, units)
  first <- step * ifelse(exact, nearest, ceiling(units))
  previous <- first - step
  outlay <- x$present_value - x$npv
  factor <- financing_project(x$rate, annual_cash = 1)$present_value
  stopifnot(all(abs(x$break_even_cash * factor - outlay) < 1e-9))
  first_npv <- first * factor - outlay
  previous_npv <- previous * factor - outlay
  stopifnot(all(first_npv >= -1e-10), all(previous_npv < 0))
  data.frame(basis = x$basis, continuous = x$break_even_cash,
             first, first_npv, previous, previous_npv)
}

# Vary only the Microsoft estimation window and the operating forecast.
financing_windows <- function(reference, assumptions, debt_weight,
                              cash = c(15, 17)) {
  fits <- reference$estimates$MSFT
  do.call(rbind, lapply(c("full", "recent"), function(window) {
    rates <- capital_beta_wacc(fits[[window]]$hc3, assumptions$risk_free,
      assumptions$equity_premium, 1 - debt_weight, assumptions$debt_cost,
      assumptions$tax_shield)
    do.call(rbind, lapply(cash, function(amount) {
      data.frame(months = if (window == "full") 60L else 36L, rates,
        annual_cash = amount, npv = financing_project(rates$wacc, amount)$npv)
    }))
  }))
}

# A receipt clears just after principal. The same tax saving remains usable.
# No permanent loss or change to the base APV is assumed in this cash test.
financing_settlement <- function(funding, late = 3) {
  stopifnot(length(late) == 1L, is.finite(late), late >= 0)
  x <- funding$summary
  rows <- funding$timeline
  due <- rows[rows$case == "stress" & rows$year == max(rows$year), ]
  stopifnot(identical(due$debt, x$debt), all(late <= due$operating_cash))
  cash_at_payment <- due$end_cash - late
  data.frame(debt = x$debt, equity = x$equity, base_apv = x$apv,
    before_delay = due$end_cash, late, cash_at_payment,
    above_floor = cash_at_payment - funding$cash_floor,
    feasible = x$passes_cash_floor & cash_at_payment >= funding$cash_floor,
    after_collection = cash_at_payment + late)
}

## ---- cs-transfer-order ----
# Same two year-3 transfers, with interest and the tax saving already booked.
financing_transfer_order <- function(funding, debt = 100, receipt = 3) {
  paths <- financing_settlement(funding, late = receipt)
  x <- paths[paths$debt == debt, ]
  stopifnot(length(debt) == 1L, is.finite(debt), nrow(x) == 1L)
  opening <- x$cash_at_payment + debt
  first <- c(receipt, -debt)
  second <- rev(first)
  closing <- opening + first + second
  stopifnot(all(abs(closing - x$after_collection) < 1e-10))
  data.frame(order = c("Customer pays first", "Bank collects first"),
             opening, first, after_first = opening + first, second, closing)
}

# Replay both complete stress histories with the same follow-on loan.
# The advance pays for the installation and has nothing due in year 2.
financing_flexibility <- function(funding, follow_on) {
  path <- funding$timeline
  stress <- path[path$case == "stress", ]
  routing <- subset(follow_on$scenarios, case == "Stress")
  first <- subset(stress, year == 1L)
  final <- subset(stress, year == 3L)
  stopifnot(identical(first$debt, final$debt), nrow(routing) == 1L)
  cash <- final$end_cash + routing$project_cash - routing$new_debt_due
  data.frame(debt = first$debt, year1_cash = first$end_cash,
    before_routing = final$end_cash, low_receipt = routing$project_cash,
    routing_due = routing$new_debt_due, after_routing = cash,
    above_floor = cash - funding$cash_floor)
}
