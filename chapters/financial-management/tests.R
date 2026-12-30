# Run with base R from any working directory; optionally pass runner output.
local({
  script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1L])
  module <- dirname(normalizePath(script, mustWork = TRUE))
  source(file.path(module, "analysis.R"), local = TRUE)
  results <- financial_management_results()
  near <- function(actual, expected) {
    stopifnot(length(actual) == length(expected),
      all(is.finite(actual)), all(abs(actual - expected) < 1e-12))
  }

  # Original examples and their distinct roles remain available.
  original_names <- c("inputs", "operating_plans", "break_even", "diversion_ceiling",
    "diversion_sensitivity", "debt_states", "expected_payoffs",
    "renegotiation_outcomes", "renegotiation_thresholds")
  stopifnot(identical(names(results)[seq_along(original_names)], original_names),
    nrow(results$diversion_sensitivity) == 1L)
  near(results$operating_plans$surplus, c(10, -5))
  near(results$diversion_sensitivity$diverted_units, 7)
  near(results$diversion_sensitivity$surplus, -5)
  near(results$expected_payoffs$shareholders, c(20, 30))
  near(results$expected_payoffs$creditor, c(80, 70))

  # All new-store contributions are counted before subtracting displaced cash.
  x <- results$diversion_cases
  near(x$gross_units, c(16, 16, 16))
  near(x$diverted_units, c(4, 6, 7))
  near(x$new_units, c(12, 10, 9))
  near(x$new_contribution, c(80, 80, 80))
  near(x$displaced_contribution, c(20, 30, 35))
  near(x$incremental_contribution, c(60, 50, 45))
  near(x$operating_cash, c(40, 30, 25))
  near(x$surplus, c(10, 0, -5))
  near(results$margin_thresholds$cash_to_cover, c(50, 70))
  near(results$margin_thresholds$volume_denominator, c(12, 16))
  near(results$margin_thresholds$margin_threshold, c(50 / 12, 70 / 16))
  near(results$margin_cases$surplus, c(10, 0, 1, -2, 0))
  unequal <- results$margin_cases[results$margin_cases$case == "Unequal margins, 4.25/5", ]
  near(c(unequal$new_contribution, unequal$displaced_contribution,
    unequal$fixed_cost, unequal$opening_investment, unequal$surplus), c(68, 20, 20, 30, -2))

  # The distinct all-solvent comparison changes risk without a mean transfer.
  x <- results$all_solvent_states
  near(x$assets, c(100, 90, 110))
  near(x$shareholders, c(20, 10, 30))
  near(x$creditor, c(80, 80, 80))
  near(results$all_solvent_expected_payoffs$assets, c(100, 100))
  near(results$all_solvent_expected_payoffs$shareholders, c(20, 20))
  near(results$all_solvent_expected_payoffs$creditor, c(80, 80))
  x <- results$claim_payoff_grid
  near(x$assets, c(0, 60, 80, 100, 140))
  near(x$shareholders, c(0, 0, 0, 20, 60))
  near(x$creditor, c(0, 60, 80, 80, 80))
  near(x$shareholders + x$creditor, x$assets)

  # Conditional investment outcomes are not the realized rejection branch.
  x <- results$offer_grid
  near(x$offer, c(8, 10, 15, 20, 22))
  near(x$shareholders_if_invest, c(-2, 0, 5, 10, 12))
  near(x$creditor_if_invest, c(72, 70, 65, 60, 58))
  stopifnot(identical(x$shareholders_accept, c(FALSE, TRUE, TRUE, TRUE, TRUE)),
    identical(x$creditor_weakly_prefers_offer, c(TRUE, TRUE, TRUE, TRUE, FALSE)))
  near(x$shareholders_after_response, c(0, 0, 5, 10, 12))
  near(x$creditor_after_response, c(60, 70, 65, 60, 58))
  near(x$contribution_paid, c(0, 10, 15, 20, 22))
  near(x$shareholders_after_response + x$creditor_after_response, c(60, 70, 70, 70, 70))
  strict <- results$strict_offer_grid
  ten <- strict[abs(strict$offer - 10) < 1e-12, ]
  cent <- strict[abs(strict$offer - 10.01) < 1e-12, ]
  stopifnot(!ten$shareholders_accept, cent$shareholders_accept)
  near(c(ten$shareholders_after_response, ten$creditor_after_response), c(0, 60))
  near(c(cent$shareholders_after_response, cent$creditor_after_response), c(0.01, 69.99))
  near(results$offer_choices$offer, c(10, 10.01))

  # Cash that can be used on Friday excludes the customer's later payment.
  x <- results$friday
  near(x$gap, c(4, 7, 10))
  near(x$draw, c(4, 7, 7))
  near(x$unfunded, c(0, 0, 3))
  near(26 + x$draw + x$unfunded, 12 + 18 + x$distribution)
  near(fm_friday(c(1, 1.01), materials = 20)$unfunded, c(0, 0.01))
  near(results$break_even$gross_units, c(8, 14))
  near(results$diversion_ceiling, 6)
  near(fm_incremental_comparison(16, 4, c(4.37, 4.38), 5, 20, 30)$surplus, c(-.08, .08))

  # The lighter debt/equity mix matches the owners' payoffs at the endpoints.
  x <- results$priority
  near(x$unpaid, c(20, 0))
  near(x$promised - x$unpaid, x$creditor)
  y <- results$financing
  near(y$assets, y$creditor + y$new_owners + y$original_owners)
  near(y$original_owners, x$shareholders)
  near(c(fm_debt_payoffs(100, 80)$shareholders,
         .75 * fm_debt_payoffs(100, 60)$shareholders), c(20, 30))

  # The bonus is a transfer. Misclassifying freight does not reduce the cost.
  x <- results$compensation
  near(x$bonus, c(1.2, 1.4, 1.2, .8))
  near(x$owners, c(4.8, 2.6, 4.8, 3.2))
  y <- results$misclassified
  near(y$owners + y$bonus, x$receipt - x$cost)
  near(y$recorded_margin, c(6, 8, 6, 8))
  near(fm_rewards(recorded = c(18, 22))$bonus[3:4], c(1.2, 1.2))
  near(c(y$owners[4], y$bonus[4]), c(2.4, 1.6))
  x <- results$covenant
  near(x$rent, c(512992, 612992))
  near(x$earnings, rep(4867958, 2L))
  near(x$coverage, 4867958 / c(802721, 902721))
  near(x$leverage, c(10512556, 11012556) / 4867958)

  limit <- results$rent_limits
  stopifnot(abs(limit$coverage - 1144462.2) < 1e-8,
    abs(limit$leverage - 1305059.4) < 1e-8)
  # Raising rent by one dollar above each limit breaches that test.
  trial <- fm_covenant(limit$coverage + c(0, .001))
  near(trial$coverage[1], 2.5)
  stopifnot(trial$coverage[2] < 2.5, all(trial$leverage < 3.5))
  trial <- fm_covenant(limit$leverage + c(0, .001))
  near(trial$leverage[1], 3.5)
  stopifnot(trial$leverage[2] > 3.5, all(trial$coverage < 2.5))
  # Commit before the state is known, or decide in each state separately.
  x <- results$completion
  near(x$owner_change, c(-10, 10))
  near(x$lender_change, c(20, 0))
  near(sum(x$owner_change * c(.5, .5)), 0)
  y <- results$funding_terms
  near(y$owner_funds, c(15, 30))
  near(y$owner_net, c(5, 5))
  near(y$lender_net, c(65, 65))
  z <- results$funding_range
  near(z$surplus, c(10, 5, 0, -5))
  near(z$lower, c(10, 15, 20, 25))
  near(z$upper, rep(20, 4))
  stopifnot(identical(z$feasible, c(TRUE, TRUE, TRUE, FALSE)))
  # Also check a receipt below the shortfall and an already solvent firm.
  near(fm_funding_range(10)$upper, 10)
  near(fm_funding_range(40, existing = 140)$lower, 0)
  base <- results$renegotiation_outcomes[c("shareholders", "creditor")]
  offers <- (0:3000) / 100
  for (cash in c(18, 30)) for (ties in c(FALSE, TRUE)) {
    x <- fm_offer_response(offers, base[1, ], base[2, ], ties, 30, cash)
    first <- max(30 - cash, if (ties) 10 else 10.01)
    ok <- offers >= first
    stopifnot(identical(x$shareholders_accept, ok))
    near(x$creditor_after_response, ifelse(ok, 80 - offers, 60))
    near(x$shareholders_after_response, ifelse(ok, offers - 10, 0))
    near(offers[which.max(x$creditor_after_response)], first)
  }
  # Reverse the right to propose. The creditor can reject and collect 60.
  # Use the same terminal payoffs as in the creditor's offer calculation.
  x <- fm_offer_response(offers, base[1, ], base[2, ], TRUE, 30, 30)
  accept <- x$creditor_if_invest >= base$creditor[1]
  owners <- ifelse(accept, x$shareholders_if_invest, base$shareholders[1])
  request <- which.max(owners)
  near(c(offers[request], owners[request], x$creditor_if_invest[request]),
       c(20, 10, 60))
  stopifnot(accept[request], !accept[request + 1L])
  small <- fm_offer_response(c(10, 10.01), base[1, ], base[2, ], FALSE, 30, 19.99)
  stopifnot(identical(small$shareholders_accept, c(FALSE, TRUE)))
  near(as.numeric(results$constrained_offer[1, ]), c(18, 12, 2, 68))
  invalid <- function(expr) inherits(try(force(expr), silent = TRUE), "try-error")
  stopifnot(invalid(fm_debt_payoffs(-1, 80)), invalid(fm_debt_payoffs(60, NA_real_)),
    invalid(fm_friday(-.01)), invalid(fm_covenant(Inf)),
    invalid(fm_offer_response(30.01, base[1, ], base[2, ])),
    invalid(fm_offer_response(10, base[1, ], base[2, ], owner_cash = -1)),
    invalid(fm_incremental_comparison(10, 11, 5, 5, 20, 30)))

  args <- commandArgs(trailingOnly = TRUE)
  checked_csv <- 0L
  if (length(args)) {
    directory <- normalizePath(args[1L], mustWork = TRUE)
    tables <- names(results)[vapply(results, is.data.frame, logical(1))]
    for (name in tables) {
      file <- file.path(directory, paste0(name, ".csv"))
      stopifnot(file.exists(file))
      csv <- utils::read.csv(file, check.names = FALSE, stringsAsFactors = FALSE)
      stopifnot(isTRUE(all.equal(csv, results[[name]], tolerance = 1e-12,
        check.attributes = FALSE)))
      checked_csv <- checked_csv + 1L
    }
  }
  cat("All base-R financial-management checks passed; CSV files checked:", checked_csv, "\n")
})
