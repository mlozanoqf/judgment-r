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
    rows <- chapters[chapters$results_module == module, , drop = FALSE]
    titles <- ifelse(grepl("^[0-9]+$", rows$printed_chapter),
                     paste0(rows$printed_chapter, ". ", rows$title), rows$title)
    cat(paste(titles, collapse = " / "), " ")
    csv <- function(name) read.csv(file.path(folder, paste0(name, ".csv")),
                                   fileEncoding = "UTF-8", stringsAsFactors = FALSE)
    objects <- function() readRDS(file.path(folder, "results.rds"))
    switch(module,
      "introduction" = stopifnot(nrow(objects()$R_packages) == 25608),
      "financial-data" = {
        x <- csv("available_payroll")
        stopifnot(x$release_date == "2020-05-08", x$payrolls_thousands == 131045)
      },
      "prices-and-returns" = {
        x <- csv("equity_stats")
        close(x$mean[x$symbol == "AMZN"], 0.00972040469665185)
      },
      "robotrader" = {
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
      "return-co-movement-and-beta" = close(csv("initial_portfolio_betas")$beta[1], 0.94639522894),
      "portfolio-allocation" = {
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
      "value-at-risk" = {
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
      "blockchain" = {
        payment <- csv("utxo-payment")$amount_btc
        close(payment, c(.80, .40, .90, .28, .02))
        close(sum(payment[1:2]), sum(payment[3:5]))
        x <- csv("block_decision")
        y <- objects()
        stopifnot(x$tx_id[1] == "tx3", x$status[1] == "Accepted",
                  isTRUE(y$signature_valid), identical(y$altered_signature_valid, FALSE),
                  identical(y$recovered_note, charToRaw("Alice pays Bob 10 with fee 0.1")),
                  length(y$signature) == 256L, length(y$cipher_text) == 256L,
                  !any(c("alice_key", "bob_key") %in% names(y)),
                  identical(y$mined_block_summary$chain_valid, c(TRUE, FALSE)))
      },
      "time-series-forecasts" = {
        x <- objects()
        stopifnot(x$ets_max_difference < 1e-8, nrow(x$ets_manual) == 12L)
        close(csv("forecast-accuracy")$MAPE[1], 2.61725892087)
      },
      "validation-and-ensembles" = {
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
          # The two 4.6.2 reference runs agree on the decisions but differ
          # in the last digits after fitting the network. Keep the tolerance.
          windows <- .Platform$OS.type == "windows"
          expected <- if (windows) 674.837243525981 else 674.837226767069
          cat(sprintf("Average RMSE %.12f (%s reference %.12f) ", rmse,
                      if (windows) "Windows" else "Linux", expected))
          close(rmse, expected, 1e-6)
        }
        close(y$test_scores$rmse[y$test_scores$model == "Regression tree"],
              519.949445589452, 1e-6)
      },
      "garch-volatility" = {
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
      "linear-factor-models" = {
        # Time-series exposure (12) and cross-sectional risk prices (13).
        fit <- csv("ff3_betas")
        stopifnot(length(unique(fit$symbol)) == 25L)
        close(subset(fit, symbol == "SMALL LoBM" & term == "Mkt_RF")$estimate,
              1.26889396399482)
        x <- subset(csv("beta_prices"), term == "Mkt_RF")
        close(c(x$free_percent, x$zero_percent), c(-0.9312821387, 0.6693441228))
      },
      "financial-management" = close(csv("operating_plans")$surplus, c(10, -5)),
      "valuing-cash-flows" = {
        purchase <- csv("investor-comparison")
        credit <- csv("borrower-comparison")
        close(purchase$paid_today_usd, c(97, 97, 100 / 1.05))
        close(purchase$received_in_one_year_usd, c(100, 101.85, 100))
        close(credit$received_today_usd, purchase$paid_today_usd)
        close(credit$repaid_in_one_year_usd, purchase$received_in_one_year_usd)
        x <- csv("quarterly-loan")
        close(x$month, 3 * 1:4)
        close(x$payment, rep(26.9220714574243, 4))
        close(sum(x$principal), 100)
        close(tail(x$closing, 1), 0)
      },
      "capital-structure" = {
        fit <- csv("candidate_betas")
        ms <- subset(fit, ticker == "MSFT")
        close(c(ms$beta_60, ms$se_60, ms$beta_36, ms$se_36),
              c(1.110165630903, 0.124215796960, 1.091446412840, 0.210629327776))
        close(csv("beta_to_wacc")$wacc[2], 0.096960911138)
        x <- csv("follow_on_recheck")
        close(x$executable_debt[2], 6.91)
        stopifnot(x$minimum_maturity_cash[2] >= 15, x$next_maturity_cash[2] < 15)
      },
      "business-valuation" = {
        x <- subset(csv("bids"), scenario == "Base")
        close(x$highest_cent, 70.38)
        stopifnot(x$surplus_at_limit_cent >= 0, x$surplus_next_cent < 0)
      },
      "payoff-functions" = {
        x <- objects()
        close(x$cl, -x$cs)
        close(x$pl, -x$ps)
        close(x$cl - x$pl, x$ST.seq - x$K)
      },
      "options-properties" = {
        close(csv("hull_convergence")$Call[1], 8.48198584932)
        pay <- csv("claim-payoffs")
        close(pay$creditor, c(70, 100, 100))
        close(pay$shareholders, c(0, 0, 30))
        close(pay$creditor + pay$shareholders, pay$assets)
        spx <- objects()$spx_market
        stopifnot(spx$pairs == 81L, all(spx$parity$forward_bid <= spx$parity$forward),
                  all(spx$parity$forward <= spx$parity$forward_ask))
        close(spx$parity$forward, c(4423.63335103137, 4443.44187590016, 4457.55051515248))
      },
      "wiener-processes" = {
        x <- csv("hull_bs_integral")
        close(x$Value[match(c("Call (integral)", "Call (c.bs)"), x$Quantity)],
              rep(7.11562739299, 2))
        grid <- csv("heat_prices")
        close(grid$dy, c(0.005, 0.0025))
        close(grid$steps, c(7200, 28800))
        close(grid$formula, rep(x$Value[x$Quantity == "Call (integral)"], 2))
        close(grid$heat, c(7.11552431136, 7.11560162240))
        close(grid$error, abs(grid$heat - grid$formula), 1e-12)
        stopifnot(grid$error[2] < 3e-5, grid$error[2] < grid$error[1] / 3)
        rod <- csv("rod_readings")
        close(rod$volatility, c(0.30, 0.15))
        close(rod$D, rod$volatility^2 / 2)
        close(rod$seconds, c(9, 2.25))
        close(rod$cm, c(0.05, 0.3875))
        close(rod$premium, (rod$celsius - 20) * 5 * exp(-0.05), 1e-10)
        close(rod$premium, c(grid$formula[2], 4.29582915604), 1e-4)
        split <- csv("split_prices")
        close(split$elapsed, (0:4) / 4)
        close(split$remaining, 1 - split$elapsed)
        close(split$present, split$average * exp(-0.05 * split$elapsed), 1e-10)
        close(split$present, rep(grid$formula[1], 5), 1e-9)
        quotes <- csv("common_vol")
        close(quotes$strike, c(4450, 4425, 4175))
        close(quotes$bid, c(89.30, 104.40, 295.70))
        close(quotes$ask, c(89.90, 104.90, 300.20))
        close(quotes$model_low[1], quotes$bid[1], 1e-8)
        close(quotes$model_high, c(89.90, 102.28022427, 279.41787552), 1e-7)
        stopifnot(all(quotes$vol_bid[-1] > quotes$vol_ask[1]))
      },
      "greeks" = {
        hedges <- objects()$g_spx_hedges
        close(hedges$baseline_forward, 4443.44187590016)
        close(hedges$comparison$purchase, c(0, 5770, 5700))
        close(hedges$comparison$parallel, c(-5557.1192604, -1455.9685543, -1910.5951211), 1e-4)
        close(hedges$comparison$skew, c(-5557.1192604, 147.6681607, 2324.9857778), 1e-4)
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
