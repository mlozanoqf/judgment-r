# Small, offline, financially meaningful regression checks for a complete chapter run.
# Run from the reader project root. An omitted argument checks all completed modules;
# "all" also requires a successful report from every program.
local({
  decision_check <- "--decisions" %in% commandArgs(TRUE)
  if (decision_check)
    cat("Decision checks. Chapter 10 is compared at reported precision.\n")
  chapters <- read.csv("chapter-map.csv", colClasses = "character")
  modules <- unique(chapters$results_module[nzchar(chapters$results_module)])
  close <- function(x, y, tolerance = 1e-8) {
    stopifnot(length(x) == length(y), all(is.finite(x)), all(abs(x - y) <= tolerance))
  }
  n <- 0L
  for (module in modules) {
    folder <- file.path("output", module)
    if (!file.exists(file.path(folder, "chapter.html"))) next
    cat(module, " ")
    csv <- function(name) read.csv(file.path(folder, paste0(name, ".csv")),
                                   fileEncoding = "UTF-8", stringsAsFactors = FALSE)
    objects <- function() readRDS(file.path(folder, "results.rds"))
    switch(module,
      "pmf-introduction" = stopifnot(nrow(objects()$R_packages) == 25608),
      "pmf-financial-data" = {
        x <- csv("available_payroll")
        stopifnot(x$release_date == "2020-05-08", x$payrolls_thousands == 131045)
      },
      "pmf-prices-returns" = {
        x <- csv("equity_stats")
        close(x$mean[x$symbol == "AMZN"], 0.00972040469665185)
      },
      "pmf-robotrader" = {
        close(csv("classrates")$Accuracy, c(62, 63))
        # Chapter 8 revisits this flat session and the two loss distributions below.
        for (method in c("Forest", "SMA11")) {
          day <- subset(csv(paste0(method, "_intraday-completed-positions")),
                        Entry_date == "2025-01-03")
          stopifnot(nrow(day) == 1L, day$Side == -1, day$Entry_price == day$Exit_price)
          close(round(day$Entry_price, 2), 243.36)
          close(round(day$Return_percent, 2), -0.11)
        }
      },
      "pmf-return-beta" = close(csv("initial_portfolio_betas")$beta[1], 0.94639522894),
      "pmf-allocation" = {
        close(csv("opt_rand_summary")$mean, 0.0264594165757804)
        x <- objects()
        trades <- csv("rebalance-audit")
        stopifnot(nrow(trades) == 285L, length(unique(trades$date)) == 95L,
                  all(trades$window_end <= trades$information_date),
                  all(trades$information_date < trades$date))
        close(trades$wealth_after, trades$wealth_before * (1 - 0.001 * trades$traded))
        w <- x$opt_roi2$weights
        stopifnot(sum(w) >= 0.99, sum(w) <= 1.01)
        path <- as.numeric(as.matrix(x$fang)[, names(w)] %*% w)
        close(c(mean(path), sd(path)), c(x$opt_roi2_mean, x$opt_roi2_sd))
        close(mean(path) / sd(path), 0.48525722009983)
        close(w[c("META", "AMZN", "NFLX", "GOOG")] / sum(w),
              c(0.375701602377, 0.298848092347, 0.205066013311, 0.120384291965))
      },
      "pmf-value-at-risk" = {
        close(csv("Results")$VaR[1], 253.385)
        panel <- csv("daily-risk-audit")
        stopifnot(nrow(panel) == 6284L, length(unique(panel$date)) == 1571L,
                  !anyDuplicated(panel[c("portfolio", "level", "date")]),
                  all(panel$last_return <= panel$preceding_close),
                  all(panel$preceding_close < panel$date), all(panel$ES >= panel$VaR))
        close(panel$excess, panel$realized - panel$VaR)
        day <- subset(panel, date == "2020-03-12" & level == .99 & portfolio == "Original weights")
        stopifnot(nrow(day) == 1L)
        close(c(day$VaR, day$ES, day$realized),
              c(219.318449345112, 385.908722036875, 983.169036719479))
        loss <- objects()
        tails <- function(z) {
          stopifnot(length(z) == 500L)
          sort(z, decreasing = TRUE)[c(5, 1)]
        }
        close(tails(loss$l), c(253.385, 477.8410), 0.0001)
        close(tails(loss$l3), c(248.89086, 501.9667), 0.0001)
      },
      "pmf-blockchain" = {
        x <- csv("block_decision")
        y <- objects()
        stopifnot(x$tx_id[1] == "tx3", x$status[1] == "Accepted",
                  isTRUE(y$signature_valid), identical(y$altered_signature_valid, FALSE),
                  identical(y$recovered_note, charToRaw("Alice pays Bob 10 with fee 0.1")),
                  length(y$signature) == 256L, length(y$cipher_text) == 256L,
                  !any(c("alice_key", "bob_key") %in% names(y)),
                  identical(y$mined_block_summary$chain_valid, c(TRUE, FALSE)))
      },
      "ch01-fpp3" = {
        x <- objects()
        stopifnot(x$ets_max_difference < 1e-8, nrow(x$ets_manual) == 12L)
        close(csv("forecast-accuracy")$MAPE[1], 2.61725892087)
      },
      "ch02-machine-learning" = {
        x <- csv("historical_predictions")
        stopifnot(nrow(x) == 72L, all(as.Date(x$origin) < as.Date(x$date)),
                  !anyDuplicated(x$date), max(as.Date(x$date)) == as.Date("2025-09-01"))
        y <- objects()
        stopifnot(nrow(y$test_tbl) == 12L, y$selected_rule == "All eligible",
                  length(y$frozen_rules[[y$selected_rule]]) == 8L)
        close(y$average$error, y$average$sales - y$average$av_fc)
        rmse <- sqrt(mean(y$average$error^2))
        close(rmse, y$test_scores$rmse[y$test_scores$model == "All eligible"])
        stopifnot(y$best_cp == 0.02, y$best_nnet$size == 5, y$best_nnet$decay == 0.01,
                  setequal(y$frozen_rules[[y$selected_rule]],
                           c("Seasonal naive", "ETS", "fable ARIMA", "NNAR",
                             "Linear regression", "Regression tree", "Neural network",
                             "forecast ARIMA")),
                  y$test_scores$model[which.min(y$test_scores$rmse)] == "Seasonal naive")
        if (decision_check) {
          cat(sprintf("Average RMSE %.12f (Linux reference %.12f) ", rmse, 674.837226767069))
          close(round(rmse, 2), 674.84)
        } else {
          close(rmse, 674.837226767069, 1e-6)
        }
        close(y$test_scores$rmse[y$test_scores$model == "Regression tree"],
              519.949445589452, 1e-6)
      },
      "ch03-garch" = {
        scores <- csv("policy_scores")
        close(scores$qlike[1], -8.49449684465, 1e-6)
        daily <- subset(csv("daily_refits"), model == "Variance targeting")
        policy <- subset(scores, model == "Variance targeting" & policy == "Daily re-estimation")
        stopifnot(nrow(daily) == 20L, nrow(policy) == 1L,
                  identical(daily$training_n[daily$date == "2020-08-05"], 1276L))
        close(with(daily, mean(log(forecast) + squared_return / forecast)), policy$qlike)
        close(with(daily, mean((forecast - squared_return)^2)), policy$mse, 1e-16)
        stopifnot(identical(order(scores$qlike), c(3L, 2L, 5L, 6L, 1L, 4L)),
                  identical(order(scores$mse), c(3L, 2L, 6L, 5L, 1L, 4L)))
      },
      "ch04-asset-pricing" = {
        # Time-series exposure (12) and cross-sectional risk prices (13).
        fit <- csv("ff3_betas")
        stopifnot(length(unique(fit$symbol)) == 25L)
        close(subset(fit, symbol == "SMALL LoBM" & term == "Mkt_RF")$estimate,
              1.26889396399482)
        x <- subset(csv("beta_prices"), term == "Mkt_RF")
        close(c(x$free_percent, x$zero_percent), c(-0.9312821387, 0.6693441228))
      },
      "ch08-financial-management" = close(csv("operating_plans")$surplus, c(10, -5)),
      "ch07-valuing-cash-flows" = {
        x <- csv("quarterly-loan")
        close(x$month, 3 * 1:4)
        close(x$payment, rep(26.9220714574243, 4))
        close(sum(x$principal), 100)
        close(tail(x$closing, 1), 0)
      },
      "ch06-capital-structure" = {
        x <- csv("follow_on_recheck")
        close(x$executable_debt[2], 6.91)
        stopifnot(x$minimum_maturity_cash[2] >= 15, x$next_maturity_cash[2] < 15)
      },
      "ch05-business-valuation" = {
        x <- subset(csv("bids"), scenario == "Base")
        close(x$highest_cent, 70.38)
        stopifnot(x$surplus_at_limit_cent >= 0, x$surplus_next_cent < 0)
      },
      "if-payoffs" = {
        x <- objects()
        close(x$cl, -x$cs)
        close(x$pl, -x$ps)
        close(x$cl - x$pl, x$ST.seq - x$K)
      },
      "if-option-properties" = close(csv("hull_convergence")$Call[1], 8.48198584932),
      "if-wiener" = {
        x <- csv("hull_bs_integral")
        close(x$Value[match(c("Call (integral)", "Call (c.bs)"), x$Quantity)],
              rep(7.11562739299, 2))
      },
      "if-greeks" = {
        x <- csv("g_ledger")
        close(sum(x$Adjusted[c(2, 4)]), 19960)
        close(x$Adjusted[5], 20000 - x$Adjusted[3])
      },
      stop("No check for ", module)
    )
    cat("OK\n")
    n <- n + 1L
  }
  if (n == 0L || (any(commandArgs(TRUE) %in% c("all", "--all")) && n != length(modules)))
    stop("Run the missing chapters first. Found ", n, " of ", length(modules), " reports.")
  cat(n, "chapter programs checked. These are selected results.\n")
})
