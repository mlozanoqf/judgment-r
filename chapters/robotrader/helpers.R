## ---- robot-sma-helper ----
sma <- function(x, n) {
  as.numeric(stats::filter(x, rep(1 / n, n), sides = 1))
}

## ---- robot-predict-helper ----
predict_direction <- function(votes) {
  factor(ifelse(votes[, "Up"] > votes[, "Down"], "Up", "Down"),
         levels = c("Down", "Up"))
}

## ---- robot-read-helper ----
# Read primary bytes and verify their identity before selecting the case.
read_frozen_aapl <- function(directory) {
  checksums <- jsonlite::read_json(file.path(directory, "reference-checksums.json"),
                                   simplifyVector = TRUE)
  for (name in names(checksums)) stopifnot(identical(
    digest::digest(file = file.path(directory, name), algo = "sha256"),
    unname(checksums[[name]])))
  manifest <- jsonlite::read_json(file.path(directory, "provider-manifest.json"),
                                  simplifyVector = TRUE)
  file <- file.path(directory, manifest$file)
  stopifnot(identical(digest::digest(file = file, algo = "sha256"),
                      manifest$sha256))
  response <- jsonlite::read_json(file, simplifyVector = FALSE)$chart$result[[1]]
  quote <- response$indicators$quote[[1]]
  numeric_field <- function(x) vapply(x, function(v)
    if (is.null(v)) NA_real_ else as.numeric(v), numeric(1))
  all_prices <- tibble(
    date = as.Date(format(as.POSIXct(as.numeric(unlist(response$timestamp)),
      origin = "1970-01-01", tz = "UTC"), tz = "America/New_York", "%Y-%m-%d")),
    open = numeric_field(quote$open), high = numeric_field(quote$high),
    low = numeric_field(quote$low), close = numeric_field(quote$close),
    volume = numeric_field(quote$volume))
  stock_raw <- all_prices |>
    filter(date >= as.Date("2023-08-04"), date <= as.Date("2025-04-08"))
  dividends <- bind_rows(lapply(response$events$dividends, function(x)
    tibble(date = as.Date(format(as.POSIXct(x$date, origin = "1970-01-01", tz = "UTC"),
                                tz = "America/New_York", "%Y-%m-%d")),
           amount = as.numeric(x$amount))))
  stopifnot(nrow(stock_raw) == 421L, !anyDuplicated(stock_raw$date),
    all(is.finite(as.matrix(stock_raw[-1]))), all(stock_raw$open > 0),
    all(stock_raw$close > 0), all(stock_raw$volume > 0),
    all(stock_raw$high >= pmax(stock_raw$open, stock_raw$close)),
    all(stock_raw$low <= pmin(stock_raw$open, stock_raw$close)))
  list(prices = stock_raw, dividends = dividends, manifest = manifest)
}

## ---- robot-sma-input-helper ----
build_sma_inputs <- function(prices) {
  prices |>
    mutate(signal_date = lag(date),
           sma11 = sma(close, 11L),
           close_lag1 = lag(close),
           sma11_lag1 = lag(sma11),
           direction = factor(if_else(return > 0, "Up", "Down"),
                              levels = c("Down", "Up")))
}

## ---- robot-build-features-helper ----
build_features <- function(prices) {
  build_sma_inputs(prices) |>
    mutate(
      volume_mean20 = sma(volume, 20L),
      distance11_lag1 = lag(close / sma11 - 1),
      intraday_return_lag1 = lag(close / open - 1),
      relative_volume20_lag1 = lag(volume / volume_mean20),
      direction = factor(if_else(return > 0, "Up", "Down"),
                         levels = c("Down", "Up")))
}

## ---- robot-path-helper ----
make_path <- function(test, position, trade_cost, short_cost_daily) {
  test |>
    select(date, open, close, return, direction) |>
    mutate(
      position = as.numeric(position),
      gross_return = position * return,
      units_traded = 2 * abs(position),
      net_return = gross_return - trade_cost * units_traded -
        short_cost_daily * (position == -1),
      gross_wealth = cumprod(1 + gross_return),
      net_wealth = cumprod(1 + net_return))
}

## ---- robot-drawdown-helper ----
max_drawdown <- function(wealth) {
  -min(c(1, wealth) / cummax(c(1, wealth)) - 1)
}

## ---- robot-gini-helper ----
gini_impurity <- function(direction) {
  share <- table(factor(direction, levels = c("Down", "Up"))) / length(direction)
  1 - sum(share^2)
}
gini_split_example <- function(data, cuts) {
  bind_rows(lapply(cuts, function(cut) {
    left <- data$Direction[data$Distance <= cut]
    right <- data$Direction[data$Distance > cut]
    weighted <- (length(left) * gini_impurity(left) +
                 length(right) * gini_impurity(right)) / nrow(data)
    tibble(Cut_percent = 100 * cut,
      Left_Up_Down = paste(sum(left == "Up"), sum(left == "Down"), sep = " / "),
      Right_Up_Down = paste(sum(right == "Up"), sum(right == "Down"), sep = " / "),
      Weighted_Gini = weighted,
      Reduction = gini_impurity(data$Direction) - weighted)
  }))
}

## ---- robot-concentration-helper ----
neutralize_largest <- function(path, k) {
  contribution <- log1p(path$net_return)
  ranked <- order(contribution, decreasing = TRUE)
  selected <- head(ranked, k)
  stopifnot(!length(selected) || all(contribution[selected] > 0))
  c(remaining_percent = 100 * expm1(sum(contribution) - sum(contribution[selected])),
    positive_log_share_percent = 100 * sum(contribution[selected]) /
      sum(contribution[contribution > 0]))
}

## ---- robot-concentration-table-helper ----
concentration_detail <- function(path, k = c(0L, 1L, 3L, 5L, 10L)) {
  values <- vapply(k, function(n) neutralize_largest(path, n), numeric(2))
  tibble(Neutralized_days = k, Remaining_percent = values[1, ],
         Positive_log_share_percent = values[2, ])
}

## ---- robot-drawdown-detail-helper ----
drawdown_detail <- function(path, robot) {
  wealth <- c(1, path$net_wealth)
  dates <- c(min(path$date) - 1L, path$date)
  running_peak <- cummax(wealth)
  dd <- 1 - wealth / running_peak
  trough <- which.max(dd)
  peak <- tail(which(wealth[seq_len(trough)] == running_peak[trough]), 1)
  candidates <- which(seq_along(wealth) > trough & wealth >= wealth[peak])
  recovery <- if (length(candidates)) candidates[1] else NA_integer_
  tibble(Robot = robot, Peak_date = dates[peak], Peak_wealth = wealth[peak],
    Trough_date = dates[trough], Trough_wealth = wealth[trough],
    Drawdown_percent = 100 * dd[trough],
    Recovery_date = dates[recovery], Recovery_wealth = wealth[recovery])
}

## ---- robot-supplement-helper ----
# Descriptive accounting on fixed signals. No fitting or signal selection.
robot_fixed_signal_supplements <- function(paths) {
  keys <- c("SMA11_LS", "Forest3_LS")
  labels <- c("SMA11", "Three-input forest")
  scenarios <- tibble(Scenario = "Base", Leg_bps = 5, Short_bps = 1)
  cost_paths <- list()
  for (i in seq_along(keys)) {
    path <- paths[[keys[i]]]
    values <- vapply(seq_len(nrow(scenarios)), function(j) {
      net <- path$gross_return - scenarios$Leg_bps[j] / 10000 * path$units_traded -
        scenarios$Short_bps[j] / 10000 * (path$position == -1)
      cost_paths[[paste(keys[i], scenarios$Scenario[j], sep = "_")]] <<-
        tibble(date = path$date, net_return = net, wealth = cumprod(1 + net))
      100 * (prod(1 + net) - 1)
    }, numeric(1))
    scenarios[[c("SMA11_net_percent", "Forest_net_percent")[i]]] <- values
  }
  concentration <- tibble(Neutralized_days = c(0L, 1L, 3L, 5L, 10L))
  largest <- list()
  drawdowns <- list()
  for (i in seq_along(keys)) {
    path <- paths[[keys[i]]]
    contribution <- log1p(path$net_return)
    stopifnot(all(path$net_return > -1),
      abs(sum(contribution) - log(tail(path$net_wealth, 1))) < 1e-13)
    ranked <- order(contribution, decreasing = TRUE)
    total_positive <- sum(contribution[contribution > 0])
    remaining <- share <- numeric(nrow(concentration))
    for (j in seq_len(nrow(concentration))) {
      k <- concentration$Neutralized_days[j]
      neutralized <- neutralize_largest(path, k)
      remaining[j] <- neutralized["remaining_percent"]
      share[j] <- neutralized["positive_log_share_percent"]
    }
    prefix <- if (i == 1) "SMA11" else "Forest"
    concentration[[paste0(prefix, "_remaining_percent")]] <- remaining
    concentration[[paste0(prefix, "_positive_log_share_percent")]] <- share
    ids <- head(ranked, 10)
    largest[[i]] <- tibble(Robot = labels[i], Rank = seq_along(ids),
      Date = path$date[ids], Net_return = path$net_return[ids],
      Log_contribution = contribution[ids])
    drawdowns[[i]] <- drawdown_detail(path, labels[i])
  }
  concentration <- concentration |>
    select(Neutralized_days, SMA11_remaining_percent, Forest_remaining_percent,
           SMA11_positive_log_share_percent, Forest_positive_log_share_percent)
  list(base_cost_check = scenarios, cost_paths = bind_rows(cost_paths, .id = "Path"),
    concentration = concentration, largest_contributors = bind_rows(largest),
    drawdown_examples = bind_rows(drawdowns))
}

## ---- robot-summary-helper ----
summarize_path <- function(path, robot, policy) {
  tibble(Robot = robot, Policy = policy,
         Gross = 100 * (tail(path$gross_wealth, 1) - 1),
         Net = 100 * (tail(path$net_wealth, 1) - 1),
         Drawdown = 100 * max_drawdown(path$net_wealth))
}

# Trace the actual fitted tree. For numerical predictors, x <= cut goes left.
## ---- robot-tree-helper ----
trace_tree <- function(fit, input, tree_index = 1L) {
  tree <- randomForest::getTree(fit, k = tree_index, labelVar = TRUE)
  node <- 1L
  rows <- list()
  while (tree[node, "status"] != -1) {
    variable <- as.character(tree[node, "split var"])
    value <- as.numeric(input[[variable]])
    cut <- tree[node, "split point"]
    left <- value <= cut
    next_node <- tree[node, if (left) "left daughter" else "right daughter"]
    rows[[length(rows) + 1L]] <- tibble(
      Node = node, Predictor = variable, Value = value, Threshold = cut,
      Branch = if (left) "left (<=)" else "right (>)", Next = next_node)
    node <- as.integer(next_node)
  }
  vote <- as.character(tree[node, "prediction"])
  rows[[length(rows) + 1L]] <- tibble(
    Node = node, Predictor = "terminal vote", Value = NA_real_, Threshold = NA_real_,
    Branch = vote, Next = NA_integer_)
  individual <- predict(fit, newdata = input, predict.all = TRUE)$individual
  stopifnot(identical(vote, as.character(individual[1, tree_index])))
  list(tree = tree_index, nodes = bind_rows(rows), terminal_node = node, vote = vote)
}

# Replay input availability by independently rebuilding each historical prefix.
## ---- robot-timing-helper ----
check_information_timing <- function(prices, model_data, fields) {
  checked <- 0L
  for (row in seq_len(nrow(model_data))) {
    date <- model_data$date[row]
    i <- match(date, prices$date)
    prefix <- prices[seq_len(i - 1L), ]
    expected <- c(
      tail(prefix$close, 1) / tail(sma(prefix$close, 11L), 1) - 1,
      tail(prefix$close, 1) / tail(prefix$open, 1) - 1,
      tail(prefix$volume, 1) / tail(sma(prefix$volume, 20L), 1))
    actual <- as.numeric(model_data[model_data$date == date, fields])
    stopifnot(identical(actual, expected))
    checked <- checked + 1L
  }
  checked
}

## ---- robot-theme-helper ----
robot_theme <- function() {
  theme_minimal(base_size = 11) +
    theme(legend.position = "bottom", legend.title = element_blank(),
          panel.grid.minor = element_blank(),
          strip.text = element_text(face = "bold"),
          plot.margin = ggplot2::margin(7, 10, 7, 7))
}

## ---- robot-initial-wealth-helper ----
add_initial_wealth <- function(data, columns) {
  initial <- data[1, , drop = FALSE]
  initial$date <- min(data$date) - 1L
  for (column in columns) initial[[column]] <- 1
  bind_rows(initial, data)
}
