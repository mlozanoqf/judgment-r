# The four configurations reuse the already verified prices and signals.
# Historical haircut calculations remain available as explicitly named history.
legacy_paths <- paths
legacy_tables <- tables
legacy_buyhold_path <- buyhold_path
legacy_plots <- plots
plots[c("wealth_gross_net", "policy_wealth", "return_context")] <- NULL

## ---- robot-account-settings ----
account_settings <- list(equity = 10000, trade_cost = 0.0005, borrow = 0.0001,
  cash_interest_and_reinvestment = "Zero interest; positive dividend claims not reinvested")

## ---- robot-account-inputs ----
account_data <- evaluation |>
  mutate(signal_date = prices$date[match(date, prices$date) - 1L],
    previous_close = prices$close[match(date, prices$date) - 1L],
    dividend = vapply(date, function(day)
      sum(frozen$dividends$amount[frozen$dividends$date == day]), numeric(1)))
stopifnot(nrow(account_data) == 100L, all(account_data$signal_date < account_data$date))
illustration_dates <- account_data$date[account_data$date >= as.Date("2025-01-27") &
  account_data$date <= as.Date("2025-02-28")]
stopifnot(length(illustration_dates) == 24L)

## ---- robot-account-pair-helper ----
account_pair <- function(signal, holding, name) {
  list(gross = simulate_account(account_data, signal, holding, net = FALSE,
    E0 = account_settings$equity, cost = account_settings$trade_cost,
    borrow = account_settings$borrow, label = name),
    net = simulate_account(account_data, signal, holding, net = TRUE,
    E0 = account_settings$equity, cost = account_settings$trade_cost,
    borrow = account_settings$borrow, label = name))
}

## ---- robot-account-references ----
reference_accounts <- list(
  Long = account_pair(rep(1, nrow(account_data)), FALSE, "Always long intraday"),
  Short = account_pair(rep(-1, nrow(account_data)), FALSE, "Always short intraday"),
  Hindsight = account_pair(sign(account_data$return), FALSE, "Hindsight-perfect direction"),
  Buyhold = account_pair(rep(1, nrow(account_data)), TRUE, "Buy-and-hold"))
tables$reference_summary <- bind_rows(lapply(reference_accounts, function(pair)
  account_summary(pair, pair$net$label)))

## ---- robot-account-sma ----
accounts <- list(
  SMA11_hold = account_pair(sma_position, TRUE, "SMA11 — Hold until reversal"),
  SMA11_intraday = account_pair(sma_position, FALSE, "SMA11 — Intraday"))

## ---- robot-account-sma-summary ----
tables$sma_account_summary <- bind_rows(lapply(accounts, function(pair)
  account_summary(pair, pair$net$label)))

## ---- robot-account-sma-operations ----
tables$sma_operations <- account_operations(account_data, accounts$SMA11_intraday,
  sma_position, illustration_dates)
tables$sma_operations$Previous_SMA11 <- sma_data$sma11_lag1[match(illustration_dates, sma_data$date)]
tables$sma_operations$Difference <- tables$sma_operations$Previous_close -
  tables$sma_operations$Previous_SMA11
tables$sma_held <- held_operations(account_data, accounts$SMA11_hold,
  sma_position, illustration_dates)

## ---- robot-account-forest ----
accounts$Forest_hold <- account_pair(forest_position, TRUE, "Random Forest — Hold until reversal")
accounts$Forest_intraday <- account_pair(forest_position, FALSE, "Random Forest — Intraday")

## ---- robot-account-forest-summary ----
tables$forest_account_summary <- bind_rows(lapply(accounts[c("Forest_hold", "Forest_intraday")],
  function(pair) account_summary(pair, pair$net$label)))

## ---- robot-account-forest-operations ----
tables$forest_operations <- account_operations(account_data, accounts$Forest_intraday,
  forest_position, illustration_dates)
operation_ids <- match(illustration_dates, test$date)
tables$forest_operations$Up_votes <- votes_test[operation_ids, "Up"]
tables$forest_operations$Total_votes <- rowSums(votes_test[operation_ids, , drop = FALSE])
tables$forest_operations$Up_fraction <- tables$forest_operations$Up_votes /
  tables$forest_operations$Total_votes
tables$forest_held <- held_operations(account_data, accounts$Forest_hold,
  forest_position, illustration_dates)

## ---- robot-account-summary ----
tables$four_summary <- bind_rows(tables$sma_account_summary, tables$forest_account_summary)

## ---- robot-account-activity ----
tables$four_execution <- bind_rows(lapply(accounts, function(pair) {
  n <- pair$net; d <- n$daily
  data.frame(Configuration = n$label, Positions = nrow(n$lots),
    Executions = nrow(n$orders),
    Reversals = sum(d$Old_shares != 0 & sign(d$Old_shares) != d$Signal),
    Long_sessions = sum(d$Shares > 0), Short_sessions = sum(d$Shares < 0),
    Overnight_intervals = sum(d$Night_side != 0), Calendar_nights = sum(d$Night_calendar_days),
    Mean_sessions_per_position = mean(n$lots$Sessions), Max_sessions = max(n$lots$Sessions),
    Fees = sum(d$Trade_fee), Borrow = sum(d$Borrow_fee),
    Maximum_marked_leverage = max(n$marks$Leverage))
}))

## ---- robot-account-attribution ----
tables$four_attribution <- bind_rows(lapply(accounts, function(pair) {
  n <- pair$net; d <- n$daily
  data.frame(Configuration = n$label, Overnight_price = sum(d$Overnight_price),
    Intraday_price = sum(d$Intraday_price), Dividends = sum(d$Dividend),
    Trading_fees = -sum(d$Trade_fee), Borrow_fees = -sum(d$Borrow_fee),
    Net_profit = tail(d$Equity, 1) - n$E0)
}))
stopifnot(all(abs(rowSums(tables$four_attribution[2:6]) -
  tables$four_attribution$Net_profit) < 1e-8))

## ---- robot-account-reconciliation ----
previous_intraday_net <- vapply(list(sma_position, forest_position), function(signal) {
  r <- signal * account_data$return - 2 * account_settings$trade_cost * abs(signal) -
    account_settings$borrow * (signal < 0)
  100 * (prod(1 + r) - 1)
}, numeric(1))
previous_buyhold_net <- 100 * ((tail(account_data$close, 1) + sum(account_data$dividend)) /
  account_data$open[1] - 1 - 2 * account_settings$trade_cost)
tables$account_reconciliation <- data.frame(
  Configuration = c("SMA11 — Intraday", "Random Forest — Intraday", "Buy-and-hold"),
  Previous_net = c(previous_intraday_net, previous_buyhold_net),
  Common_account_net = c(tables$four_summary$Net[c(2, 4)], tables$reference_summary$Net[4]))
tables$account_reconciliation$Difference_pp <- tables$account_reconciliation$Common_account_net -
  tables$account_reconciliation$Previous_net

## ---- robot-account-drawdown ----
tables$four_drawdown <- bind_rows(lapply(accounts, function(pair) {
  n <- pair$net
  drawdown_detail(data.frame(date = n$daily$Date,
    net_wealth = n$daily$Equity / n$E0), n$label)
}))

## ---- robot-account-concentration ----
tables$four_concentration <- bind_rows(lapply(accounts, function(pair) {
  d <- concentration_detail(data.frame(net_return = pair$net$daily$Return))
  data.frame(Configuration = pair$net$label, d)
}))

## ---- robot-account-episodes ----
episode_dates <- as.Date(c("2025-02-10", "2025-04-03", "2025-04-04", "2025-04-07", "2025-04-08"))
tables$four_episodes <- bind_rows(lapply(accounts, function(pair) {
  d <- pair$net$daily[pair$net$daily$Date %in% episode_dates, ]
  data.frame(Configuration = pair$net$label, d)
}))
## ---- robot-account-subperiods ----
# Subperiod performance uses ratios of recorded wealth, not an independently
# reset model or a hindsight-selected entry date.
subperiod_ends <- as.Date(c("2024-11-11", "2024-12-31", "2025-03-31", "2025-04-08"))
tables$four_subperiods <- bind_rows(lapply(accounts, function(pair) {
  d <- pair$net$daily
  wealth <- vapply(subperiod_ends, function(day) {
    found <- which(d$Date <= day)
    if (length(found)) d$Equity[max(found)] else pair$net$E0
  }, numeric(1))
  data.frame(Configuration = pair$net$label,
    Period = c("12 Nov–31 Dec", "Jan–Mar", "1–8 Apr"),
    Net_percent = 100 * (wealth[-1] / wealth[-length(wealth)] - 1))
}))

## ---- robot-account-checks ----
signals_list <- list(SMA11 = sma_position, Forest = forest_position)
stopifnot(identical(as.numeric(sma_position), as.numeric(reference$sma_path$position)),
  identical(as.numeric(forest_position), as.numeric(reference$forest_path$position)),
  identical(unname(votes_test), unname(reference$votes)))
checks$four_accounts <- TRUE
checks$shared_cash_ledger <- TRUE
checks$historical_haircut_paths_preserved <- TRUE

## ---- robot-plot-account-colors ----
account_colors <- c("SMA11 — Hold until reversal" = "#165A96",
  "SMA11 — Intraday" = "#D55E00",
  "Random Forest — Hold until reversal" = "#8E3B91",
  "Random Forest — Intraday" = "#222222", "Buy-and-hold" = "#888888")

## ---- robot-plot-sma-hold-wealth ----
plots$sma_hold_wealth <- account_wealth_plot(
  c(accounts["SMA11_hold"], reference_accounts["Buyhold"]), account_colors)

## ---- robot-plot-sma-policy-wealth ----
plots$sma_policy_wealth <- account_wealth_plot(
  accounts[c("SMA11_hold", "SMA11_intraday")], account_colors)

## ---- robot-plot-forest-policy-wealth ----
plots$forest_policy_wealth <- account_wealth_plot(
  accounts[c("Forest_hold", "Forest_intraday")], account_colors)

## ---- robot-plot-four-net ----
plots$comparison_net <- account_wealth_plot(
  c(accounts, reference_accounts["Buyhold"]), account_colors, net_only = TRUE)

## ---- robot-account-main-exports ----
# Main paths use the common ledger. Old haircut paths and long/cash calculations
# remain explicitly available under legacy_paths and legacy_tables.
paths <- lapply(accounts, function(pair) data.frame(
  date = pair$net$daily$Date, position = pair$net$daily$Signal,
  shares = pair$net$daily$Shares,
  gross_return = pair$gross$daily$Return, net_return = pair$net$daily$Return,
  gross_wealth = pair$gross$daily$Equity / pair$gross$E0,
  net_wealth = pair$net$daily$Equity / pair$net$E0))
buyhold_path <- data.frame(date = reference_accounts$Buyhold$net$daily$Date,
  gross_wealth = reference_accounts$Buyhold$gross$daily$Equity / account_settings$equity,
  net_wealth = reference_accounts$Buyhold$net$daily$Equity / account_settings$equity)
tables$financialsummary <- tables$four_summary

## ---- robot-account-contrasting-days ----
contrast_dates <- as.Date(c("2024-11-12", "2025-01-16", "2025-01-31"))
tables$contrastingdays <- bind_rows(lapply(contrast_dates, function(date) {
  i <- match(date, account_data$date)
  data.frame(Date = date, Stock_return = 100 * account_data$return[i],
    SMA11_net = 100 * accounts$SMA11_intraday$net$daily$Return[i],
    Forest_net = 100 * accounts$Forest_intraday$net$daily$Return[i])
}))

## ---- robot-account-conditional-returns ----
tables$economic_by_direction <- bind_rows(lapply(c("SMA11_intraday", "Forest_intraday"), function(key) {
  d <- accounts[[key]]$net$daily
  bind_rows(lapply(c("Up", "Down"), function(direction) {
    values <- d$Return[as.character(test$direction) == direction]
    data.frame(Robot = accounts[[key]]$net$label, Actual = direction,
      Sessions = length(values), Mean_net = 100 * mean(values),
      Sum_log_growth = sum(log1p(values)))
  }))
}))

## ---- robot-account-export-scope ----
main_table_names <- c("timeline", "sample", "returns_summary", "inputs", "treepath",
  "voteexamples", "confusion", "classrates", "rocpoints", "gini_candidates",
  "reference_summary", "sma_account_summary", "forest_account_summary",
  "sma_operations", "forest_operations", "sma_held", "forest_held", "four_summary",
  "four_execution", "four_attribution", "account_reconciliation", "four_drawdown",
  "four_concentration", "four_episodes", "four_subperiods", "contrastingdays",
  "economic_by_direction", "financialsummary")
tables <- tables[main_table_names]

