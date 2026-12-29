# Fixed-share cash accounting; no new signal or forecasting model.
## ---- robot-account-ledger ----
simulate_account <- function (data, target, holding = TRUE, net = TRUE, E0 = 10000, cost = 5e-04, borrow = 1e-04,
    label = "")
{
    required <- c("date", "open", "close", "previous_close", "dividend")
    if (!all(required %in% names(data)) || nrow(data) < 1L ||
        length(target) != nrow(data) || any(!target %in% c(-1, 0, 1)) ||
        any(!is.finite(as.matrix(data[c("open", "close", "previous_close", "dividend")]))) ||
        any(data$open <= 0 | data$close <= 0 | data$previous_close <= 0) ||
        anyDuplicated(data$date) || any(diff(data$date) <= 0) ||
        !is.finite(E0) || E0 <= 0 || cost < 0 || borrow < 0)
        stop("Account needs ordered, finite prices, valid targets, positive equity and nonnegative fees.")
    if (!net) {
        cost <- 0
        borrow <- 0
    }
    q <- 0
    cash <- E0
    claim <- 0
    lot <- NULL
    lots <- list()
    orders <- list()
    rows <- list()
    marks <- list()
    previous_close <- data$previous_close[1]
    previous_equity <- E0
    previous_open <- NA_real_
    previous_date <- data$date[1]
    order_n <- 0L
    lot_n <- 0L
    mark <- function(i, phase, price) {
        w <- cash + q * price + claim
        marks[[length(marks) + 1L]] <<- data.frame(Date = data$date[i], Phase = phase, Equity = w,
            Leverage = if (w > 0)
                abs(q * price)/w
            else Inf)
    }
    for (i in seq_len(nrow(data))) {
        date <- data$date[i]
        O <- data$open[i]
        C <- data$close[i]
        q_old <- q
        fee_day <- 0
        fee_trade <- 0
        # The position carried from the previous close owns the ex-date right.
        entitlement <- q_old * data$dividend[i]
        claim <- claim + entitlement
        extra_days <- if (i > 1)
            as.numeric(date - previous_date) - 1
        else 0
        weekend_fee <- if (q_old < 0)
            borrow * abs(q_old) * previous_open * extra_days
        else 0
        cash <- cash - weekend_fee
        if (!is.null(lot)) {
            lot$Dividend <- lot$Dividend + entitlement
            lot$Borrow <- lot$Borrow + weekend_fee
        }
        overnight_price <- q_old * (O - previous_close)
        overnight_return <- (overnight_price + entitlement - weekend_fee)/previous_equity
        mark(i, "open_before_orders", O)
        # Repeated signals preserve shares. A reversal closes before opening.
        if (sign(q) != target[i]) {
            if (q != 0) {
                fee <- cost * abs(q) * O
                cash <- cash + q * O - fee
                fee_trade <- fee_trade + fee
                order_n <- order_n + 1L
                orders[[order_n]] <- data.frame(Date = date, When = "open", Action = "exit",
                  Side = sign(q), Shares = -q, Price = O, Notional = abs(q) * O, Fee = fee,
                  Lot = lot$ID)
                lot$Exit_date <- as.character(date)
                lot$Exit_when <- "open"
                lot$Exit_price <- O
                lot$Exit_fee <- fee
                lot$PnL <- lot$Shares * (O - lot$Entry_price) + lot$Dividend - lot$Entry_fee -
                  lot$Exit_fee - lot$Borrow
                lots[[length(lots) + 1L]] <- as.data.frame(lot, stringsAsFactors = FALSE)
                lot <- NULL
                q <- 0
            }
            if (target[i] != 0) {
                # Positive dividend receivables are not reinvested.
                available <- cash + min(claim, 0)
                if (available <= 0)
                  stop("Insufficient capital for new position")
                notional <- available/(1 + cost)
                q <- target[i] * notional/O
                fee <- cost * notional
                cash <- cash - q * O - fee
                fee_trade <- fee_trade + fee
                lot_n <- lot_n + 1L
                lot <- list(ID = lot_n, Side = target[i], Entry_date = as.character(date),
                  Entry_when = "open", Entry_price = O, Shares = q, Entry_notional = notional,
                  Entry_fee = fee, Dividend = 0, Borrow = 0, Sessions = 0L)
                order_n <- order_n + 1L
                orders[[order_n]] <- data.frame(Date = date, When = "open", Action = "entry",
                  Side = sign(q), Shares = q, Price = O, Notional = notional, Fee = fee,
                  Lot = lot_n)
            }
        }
        q_after_open <- q
        mark(i, "open_after_orders", O)
        if (!is.null(lot))
            lot$Sessions <- lot$Sessions + 1L
        intraday_price <- q_after_open * (C - O)
        fee_day <- if (q_after_open < 0)
            borrow * abs(q_after_open) * O
        else 0
        cash <- cash - fee_day
        if (!is.null(lot))
            lot$Borrow <- lot$Borrow + fee_day
        mark(i, "close_before_exit", C)
        # Intraday exits daily; a held book is forced flat at the final close.
        if ((!holding || i == nrow(data)) && q != 0) {
            fee <- cost * abs(q) * C
            cash <- cash + q * C - fee
            fee_trade <- fee_trade + fee
            order_n <- order_n + 1L
            orders[[order_n]] <- data.frame(Date = date, When = "close", Action = "exit",
                Side = sign(q), Shares = -q, Price = C, Notional = abs(q) * C, Fee = fee,
                Lot = lot$ID)
            lot$Exit_date <- as.character(date)
            lot$Exit_when <- "close"
            lot$Exit_price <- C
            lot$Exit_fee <- fee
            lot$PnL <- lot$Shares * (C - lot$Entry_price) + lot$Dividend - lot$Entry_fee -
                lot$Exit_fee - lot$Borrow
            lots[[length(lots) + 1L]] <- as.data.frame(lot, stringsAsFactors = FALSE)
            lot <- NULL
            q <- 0
        }
        equity <- cash + q * C + claim
        mark(i, "close_after_orders", C)
        error <- equity - previous_equity - (overnight_price + entitlement + intraday_price -
            fee_trade - weekend_fee - fee_day)
        if (abs(error) > 1e-08)
            stop("Ledger reconciliation error")
        next_gap <- if (i < nrow(data))
            as.numeric(data$date[i + 1] - date)
        else 0
        rows[[i]] <- data.frame(Date = date, Signal = target[i], Old_shares = q_old, Shares = q_after_open,
            End_shares = q, Cash = cash, Claim = claim, Equity = equity, Return = equity/previous_equity -
                1, Overnight_price = overnight_price, Dividend = entitlement, Intraday_price = intraday_price,
            Trade_fee = fee_trade, Borrow_fee = weekend_fee + fee_day, Overnight_return = overnight_return,
            Night_side = if (i < nrow(data))
                sign(q)
            else 0, Night_calendar_days = if (q != 0)
                next_gap
            else 0, Short_billing_units = if (q_old < 0)
                extra_days
            else 0, Day_borrow_units = as.integer(q_after_open < 0), Ledger_error = error)
        previous_equity <- equity
        previous_close <- C
        previous_open <- O
        previous_date <- date
    }
    daily <- do.call(rbind, rows)
    trades <- if (length(orders))
        do.call(rbind, orders)
    else data.frame()
    lot_table <- if (length(lots))
        do.call(rbind, lots)
    else data.frame()
    mark_table <- do.call(rbind, marks)
    if (q != 0 || !is.null(lot))
        stop("Final position not flat")
    if (length(lots) && abs(sum(lot_table$PnL) - (tail(daily$Equity, 1) - E0)) > 1e-08)
        stop("Lot PnL does not reconcile")
    list(daily = daily, orders = trades, lots = lot_table, marks = mark_table, E0 = E0, label = label,
        holding = holding, net = net)
}

## ---- robot-account-summary-helper ----
account_summary <- function(pair, name) {
  g <- pair$gross; n <- pair$net
  w <- c(n$E0, n$daily$Equity)
  data.frame(Configuration = name,
    Gross = 100 * (tail(g$daily$Equity, 1) / g$E0 - 1),
    Net = 100 * (tail(n$daily$Equity, 1) / n$E0 - 1),
    Drawdown = 100 * max(1 - w / cummax(w)))
}

## ---- robot-account-operation-helper ----
account_operations <- function(input, pair, signal, window_dates, votes = NULL) {
  j <- match(window_dates, input$date)
  x <- input[j, ]; n <- pair$net$daily[j, ]; g <- pair$gross$daily[j, ]
  data.frame(Information_date = x$signal_date, Execution_date = x$date,
    Previous_close = x$previous_close, Signal = ifelse(signal[j] > 0, "B", "S"),
    Open = x$open, Close = x$close, Move = x$close - x$open,
    Gross_percent = 100 * g$Return, Net_percent = 100 * n$Return,
    Correct = ifelse(signal[j] > 0, "Up", "Down") == ifelse(x$close > x$open, "Up", "Down"))
}

## ---- robot-account-held-operation-helper ----
held_operations <- function(input, pair, signal, window_dates) {
  j <- match(window_dates, input$date)
  d <- pair$net$daily[j, ]
  action <- ifelse(d$Old_shares == 0, "Open", ifelse(sign(d$Old_shares) == signal[j], "Maintain", "Reverse"))
  data.frame(Information_date = input$signal_date[j], Execution_date = input$date[j],
    Signal = ifelse(signal[j] > 0, "B", "S"), Action = action,
    Carried_shares = d$Old_shares, Shares_after_open = d$Shares,
    Open = input$open[j], Close = input$close[j],
    Overnight_PnL = d$Overnight_price, Intraday_PnL = d$Intraday_price,
    Trading_fees = d$Trade_fee, Borrow_fees = d$Borrow_fee, Dividend = d$Dividend,
    Net_percent = 100 * d$Return, Equity = d$Equity)
}

## ---- robot-account-plot-helper ----
account_wealth_data <- function(pairs) {
  bind_rows(lapply(pairs, function(pair) {
    bind_rows(lapply(c("gross", "net"), function(view) {
      a <- pair[[view]]
      data.frame(date = c(min(a$daily$Date) - 1L, a$daily$Date),
        Wealth = c(1, a$daily$Equity / a$E0), Configuration = a$label,
        View = if (view == "gross") "Gross" else "Net")
    }))
  }))
}
account_wealth_plot <- function(pairs, colors, net_only = FALSE) {
  d <- account_wealth_data(pairs)
  d <- d[!(d$Configuration == "Buy-and-hold" & d$View == "Gross"), ]
  if (net_only) d <- d[d$View == "Net", ]
  endpoints <- d |>
    group_by(Configuration, View) |>
    slice_max(date, n = 1, with_ties = FALSE) |>
    ungroup()
  p <- ggplot(d, aes(date, Wealth, color = Configuration, alpha = View)) +
    geom_hline(yintercept = 1, color = "grey80", linewidth = .3) +
    geom_line(data = d[d$View == "Gross", ], linewidth = .9) +
    geom_line(data = d[d$View == "Net", ], linewidth = .9) +
    geom_point(data = endpoints[endpoints$View == "Gross", ],
      shape = 16, size = 2, show.legend = FALSE) +
    geom_point(data = endpoints[endpoints$View == "Net", ],
      shape = 16, size = 2, show.legend = FALSE) +
    scale_color_manual(values = colors,
      labels = function(x) sub(" — ", "\n", x, fixed = TRUE)) +
    scale_alpha_manual(values = c(Gross = .30, Net = 1)) +
    labs(x = NULL, y = "Wealth from 1") + robot_theme() +
    theme(legend.box = "vertical") +
    guides(color = guide_legend(ncol = 2, order = 1,
      override.aes = list(alpha = 1, linewidth = 1)),
      alpha = guide_legend(nrow = 1, order = 2,
      override.aes = list(color = "grey25", linewidth = .9)))
  if (net_only) p <- p + guides(alpha = "none")
  p
}
