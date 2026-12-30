## ---- tbl-value-at-risk-normal-comparison ----
normal_portfolio_summary <- data.frame(
  Covariance = c("Equal observation weights", "EWMA"),
  "Daily loss variance" = c(Pvar, Pvar_EWMA),
  "Daily loss SD" = c(Psd, Psd_EWMA),
  "99% threshold" = c(VaR.ew, VaR.ewma),
  check.names = FALSE
)
## ---- tbl-blockchain-concept-8 ----
# Account for the two spent outputs in satoshis before displaying BTC.
 units <- 1e8
 inputs <- c(80000000, 40000000)
 outputs <- c(90000000, 28000000)
 fee <- sum(inputs) - sum(outputs)
 stopifnot(fee >= 0, sum(outputs) + fee == sum(inputs))
 transaction <- data.frame(
   side = c("Input", "Input", "Output", "Output", "Fee"),
   reference = c("Previous output 1", "Previous output 2", "New output 1",
                 "New output 2", "Implicit remainder"),
   amount_btc = c(inputs, outputs, fee) / units,
   controlled_by = c("Alice key", "Alice key", "Bob key", "Alice key", "Miner"),
   role = c("Spent source of value", "Spent source of value", "Payment to receiver",
            "Change back to sender", "Incentive for inclusion"))
## ---- fig-ff25-surface-original ----
# Editable 2D layer for the 3D illustration. The full renderer requires optional graphics tools.
surface_data <- portfolio_surface_data
surface_plot <- ggplot2::ggplot(
  surface_data,
  ggplot2::aes(x = ME, y = BM, fill = raw_return_percent)
) +
  ggplot2::geom_raster() +
  ggplot2::scale_fill_viridis_c(option = "C") +
  ggplot2::scale_x_continuous(breaks = 1:5) +
  ggplot2::scale_y_continuous(breaks = 1:5) +
  ggplot2::labs(
    x = "ME (small to big)",
    y = "BM (low to high)",
    fill = NULL
  ) +
  ggplot2::theme_minimal(base_size = 12) +
  ggplot2::theme(legend.title = ggplot2::element_blank())
## ---- tbl-vf-investor-comparison ----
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
## ---- tbl-vf-borrower-comparison ----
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
## ---- tbl-merton-claim-payoffs ----
# One promised amount and three possible asset values at maturity.
 assets <- c(70, 100, 130)
 promise <- 100
 creditor <- pmin(assets, promise)
 shareholders <- pmax(assets - promise, 0)
 stopifnot(all(creditor + shareholders == assets))
 claims <- data.frame(assets, creditor, shareholders)
