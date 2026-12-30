# Complete results implementation; named blocks supply the printed core excerpts.

## ---- robot-read-data ----
frozen <- read_frozen_aapl(file.path(res_module_dir, "data"))
stock_raw <- frozen$prices

## ---- robot-returns ----
prices <- stock_raw |>
  mutate(close_return = close / lag(close) - 1,
         overnight_return = open / lag(close) - 1,
         return = close / open - 1) |>
  filter(!is.na(close_return))
stopifnot(nrow(prices) == 420L)

## ---- robot-evaluation-calendar ----
tables <- list()
evaluation <- prices |>
  filter(date >= as.Date("2024-11-12"), date <= as.Date("2025-04-08"))
warmup_dates <- tail(prices$date[prices$date < min(evaluation$date)], 11L)
evaluation_calendar <- tibble(
  Purpose = c("SMA11 initialization", "Trading evaluation"),
  From = c(min(warmup_dates), min(evaluation$date)),
  Through = c(max(warmup_dates), max(evaluation$date)), Sessions = c(11L, 100L))

## ---- robot-sma-prepare ----
sma_data <- build_sma_inputs(prices) |>
  filter(date >= as.Date("2024-11-12"), date <= as.Date("2025-04-08"))

## ---- robot-sma-rule ----
sma_position <- sign(sma_data$close_lag1 / sma_data$sma11_lag1 - 1)
sma_prediction <- factor(ifelse(sma_position > 0, "Up", "Down"),
                         levels = c("Down", "Up"))
# No equality occurs here; the trading rule uses cash at equality.
stopifnot(!any(sma_position == 0))

## ---- robot-costs ----
trade_cost <- 0.0005
short_cost_daily <- 0.0001

## ---- robot-sma-paths ----
paths <- list(
  SMA11_LS = make_path(sma_data, sma_position, trade_cost, short_cost_daily),
  SMA11_LC = make_path(sma_data, pmax(sma_position, 0), trade_cost, short_cost_daily))

## ---- robot-first-sma-operation ----
first_sma <- sma_data[1, ]
first_sma_values <- c(
  previous_close = first_sma$close_lag1,
  previous_sma11 = first_sma$sma11_lag1,
  opening = first_sma$open, closing = first_sma$close,
  position = sma_position[1],
  stock_return_percent = 100 * first_sma$return,
  gross_return_percent = 100 * paths$SMA11_LS$gross_return[1],
  net_return_percent = 100 * paths$SMA11_LS$net_return[1],
  net_wealth = paths$SMA11_LS$net_wealth[1])

## ---- robot-sma-summary ----
sma_summary <- bind_rows(
  summarize_path(paths$SMA11_LS, "SMA11", "Long/short"),
  summarize_path(paths$SMA11_LC, "SMA11", "Long/cash"))

## ---- robot-features ----
features <- build_features(prices)
fields <- c("distance11_lag1", "intraday_return_lag1",
            "relative_volume20_lag1")
model_data <- features |>
  filter(date >= as.Date("2023-09-05"), date <= as.Date("2025-04-08"))
stopifnot(nrow(model_data) == 400L,
          all(is.finite(as.matrix(model_data[fields]))),
          all(model_data$signal_date < model_data$date))

## ---- robot-split ----
train <- model_data |> filter(date <= as.Date("2024-11-11"))
test <- model_data |> filter(date >= as.Date("2024-11-12"))
stopifnot(nrow(train) == 300L, nrow(test) == 100L,
          max(train$date) < min(test$date), identical(test$date, sma_data$date))

## ---- robot-gini-example ----
# Hypothetical observations for comparing candidate splits.
gini_data <- tibble(
  Distance = c(-.03, -.02, -.01, 0, .01, .02, .03, .04),
  Direction = c("Down", "Down", "Up", "Down", "Up", "Up", "Down", "Up"))
gini_candidates <- gini_split_example(gini_data, cuts = c(-.015, .005))
stopifnot(abs(gini_candidates$Weighted_Gini[1] - 1/3) < 1e-15,
          abs(gini_candidates$Weighted_Gini[2] - 3/8) < 1e-15)

## ---- robot-fit ----
set.seed(13)
fit_rf <- randomForest(
  direction ~ distance11_lag1 + intraday_return_lag1 + relative_volume20_lag1,
  data = train, ntree = 500, mtry = 2, nodesize = 1)

## ---- robot-votes ----
votes_test <- predict(fit_rf, newdata = test[fields],
                      type = "vote", norm.votes = FALSE)
pred_test <- predict_direction(votes_test)
forest_position <- ifelse(pred_test == "Up", 1, -1)
stopifnot(all(rowSums(votes_test) == 500L))

## ---- robot-policy ----
paths$Forest3_LS <- make_path(test, forest_position, trade_cost, short_cost_daily)
paths$Forest3_LC <- make_path(test, pmax(forest_position, 0), trade_cost, short_cost_daily)
paths$always_long <- make_path(test, rep(1, nrow(test)), trade_cost, short_cost_daily)

## ---- robot-cost-record ----
cost_assumptions <- tibble(
  Quantity = c("Entry, per active session", "Exit, per active session", "Short, per short session", "Cash return"),
  Decimal = c(trade_cost, trade_cost, short_cost_daily, 0),
  Basis_points = c(10000 * trade_cost, 10000 * trade_cost, 10000 * short_cost_daily, 0))

## ---- robot-roc ----
up_score <- votes_test[, "Up"] / 500
is_up <- test$direction == "Up"
thresholds <- c(Inf, sort(unique(up_score), decreasing = TRUE), -Inf)
roc_data <- bind_rows(lapply(thresholds, function(threshold) {
  positive <- up_score > threshold
  tibble(threshold = threshold,
         FPR = sum(positive & !is_up) / sum(!is_up),
         TPR = sum(positive & is_up) / sum(is_up))
}))
score_difference <- outer(up_score[is_up], up_score[!is_up], "-")
auc <- mean((score_difference > 0) + 0.5 * (score_difference == 0))

## ---- robot-buyhold ----
entry_open <- evaluation$open[1]
dividends_test <- frozen$dividends |>
  filter(date > min(evaluation$date), date <= max(evaluation$date))
dividend_credit <- vapply(evaluation$date, function(date)
  sum(dividends_test$amount[dividends_test$date <= date]), numeric(1))
buyhold_path <- tibble(
  date = evaluation$date,
  price_wealth = evaluation$close / entry_open,
  dividend_credit = dividend_credit / entry_open,
  gross_wealth = price_wealth + dividend_credit,
  net_wealth = gross_wealth - trade_cost -
    trade_cost * (date == max(evaluation$date)))
stopifnot(nrow(dividends_test) == 1L,
          dividends_test$date == as.Date("2025-02-10"),
          dividends_test$amount == 0.25)

## ---- robot-forest-summary ----
forest_summary <- bind_rows(
  summarize_path(paths$Forest3_LS, "Three-input forest", "Long/short"),
  summarize_path(paths$Forest3_LC, "Three-input forest", "Long/cash"))

## ---- robot-tree-trace ----
# Tree 8 has a short inspectable path for the first session. Choosing a tree
# for illustration does not change the fitted forest, votes or trading rule.
tree_trace <- trace_tree(fit_rf, test[1, fields], tree_index = 8L)

## ---- robot-check-reference ----
reference <- readRDS(file.path(res_module_dir, "data", "reference-results.rds"))
stopifnot(identical(fields, reference$fields),
          identical(model_data$date, reference$data$date),
          identical(model_data$signal_date, reference$data$signal_date),
          identical(model_data$return, reference$data$return),
          identical(model_data$direction, reference$data$direction))
for (field in fields) stopifnot(identical(model_data[[field]], reference$data[[field]]))
stopifnot(identical(unname(votes_test), unname(reference$votes)))
for (field in c("position", "gross_return", "net_return", "gross_wealth", "net_wealth")) {
  stopifnot(identical(as.numeric(paths$Forest3_LS[[field]]),
                      as.numeric(reference$forest_path[[field]])),
            identical(as.numeric(paths$SMA11_LS[[field]]),
                      as.numeric(reference$sma_path[[field]])))
}
checked_prefixes <- check_information_timing(prices, model_data, fields)

# Numeric payloads: rounding is confined to the printed table, never the calculation.
## ---- robot-tables ----
tables$timeline <- tibble(
  Moment = c("After close t-1", "Before opening t", "Opening t", "Closing t"),
  Information = c("Previous O, C, volume and history", "Same completed-session inputs", "Official opening price O(t)", "Official closing price C(t)"),
  Decision = c("Compute signal for session t", "Prepare directional order", "Enter predetermined position", "Exit; measure return and label"),
  Role = c("Permitted predictors", "No O(t) or C(t) available", "Backtest entry; not an input", "Backtest exit/label; not an input"))
## ---- robot-table-sample ----
tables$sample <- tibble(
  Block = c("Selected raw history", "Feature history", "Forest training", "Common evaluation"),
  Start = as.Date(c("2023-08-04", "2023-08-07", "2023-09-05", "2024-11-12")),
  End = as.Date(c("2025-04-08", "2025-04-08", "2024-11-11", "2025-04-08")),
  Sessions = c(421L, 420L, 300L, 100L))
## ---- robot-table-return-summary ----
tables$returns_summary <- bind_rows(lapply(c("Training", "Evaluation"), function(block) {
  data <- if (block == "Training") train else test
  bind_rows(lapply(c("close_return", "overnight_return", "return"), function(field)
    tibble(Period = block,
           Interval = c(close_return = "Close to close", overnight_return = "Overnight", return = "Open to close")[[field]],
           Mean = 100 * mean(data[[field]]), SD = 100 * sd(data[[field]]),
           Positive = sum(data[[field]] > 0))))
}))
## ---- robot-table-inputs ----
feature_example <- model_data |> filter(date == min(evaluation$date))
tables$inputs <- tibble(Predictor = c("Distance to SMA11", "Previous intraday return", "Relative volume"),
  R_object = fields, Value = as.numeric(feature_example[1, fields]),
  Units = c("Decimal distance", "Decimal return", "Ratio"))
## ---- robot-table-first-trade ----
first <- test[1, ]
tables$firsttrade <- tibble(
  Quantity = c("Signal date", "Execution date", "Previous close (USD)", "Previous SMA11 (USD)",
               "Entry open (USD)", "Exit close (USD)", "Position", "Gross return (%)", "Net return (%)"),
  SMA11 = c(as.character(first$signal_date), as.character(first$date),
            sprintf("%.8f", first$close_lag1), sprintf("%.8f", first$sma11_lag1),
            sprintf("%.8f", first$open), sprintf("%.8f", first$close),
            as.character(sma_position[1]), sprintf("%.8f", 100 * paths$SMA11_LS$gross_return[1]),
            sprintf("%.8f", 100 * paths$SMA11_LS$net_return[1])),
  Forest = c(as.character(first$signal_date), as.character(first$date),
             sprintf("%.8f", first$close_lag1), sprintf("%.8f", first$sma11_lag1),
             sprintf("%.8f", first$open), sprintf("%.8f", first$close),
             as.character(forest_position[1]), sprintf("%.8f", 100 * paths$Forest3_LS$gross_return[1]),
             sprintf("%.8f", 100 * paths$Forest3_LS$net_return[1])))
## ---- robot-table-tree-path ----
node_data <- tree_trace$nodes
tables$treepath <- tibble(
  Node = node_data$Node,
  Input = ifelse(node_data$Predictor == "distance11_lag1", "Distance",
          ifelse(node_data$Predictor == "intraday_return_lag1", "Intraday",
          ifelse(node_data$Predictor == "relative_volume20_lag1", "Volume", "Leaf"))),
  Value = node_data$Value, Threshold = node_data$Threshold,
  Result = ifelse(is.na(node_data$Next), node_data$Branch,
                  paste0(node_data$Branch, " to ", node_data$Next)))
## ---- robot-table-vote-examples ----
example_dates <- as.Date(c("2024-11-12", "2024-11-13", "2025-01-16", "2025-01-31"))
example_ids <- match(example_dates, test$date)
tables$voteexamples <- tibble(Date = example_dates, Down = votes_test[example_ids, "Down"],
  Up = votes_test[example_ids, "Up"], Prediction = as.character(pred_test[example_ids]),
  Actual = as.character(test$direction[example_ids]))
## ---- robot-confusion-calculation ----
make_confusion <- function(prediction, robot) {
  conf <- table(Actual = test$direction, Predicted = prediction)
  tibble(Robot = robot, Actual = rownames(conf), Predicted_Down = as.integer(conf[, "Down"]),
         Predicted_Up = as.integer(conf[, "Up"]), Total = as.integer(rowSums(conf)))
}
tables$confusion <- bind_rows(make_confusion(sma_prediction, "SMA11"),
                              make_confusion(pred_test, "Three-input forest"))
## ---- robot-class-rate-calculation ----
class_rates <- function(prediction, robot) {
  conf <- table(Actual = test$direction, Predicted = prediction)
  tibble(Robot = robot, Accuracy = 100 * mean(test$direction == prediction),
    Up_recall = 100 * conf["Up", "Up"] / sum(conf["Up", ]),
    Down_recall = 100 * conf["Down", "Down"] / sum(conf["Down", ]),
    Up_precision = 100 * conf["Up", "Up"] / sum(conf[, "Up"]))
}
tables$classrates <- bind_rows(class_rates(sma_prediction, "SMA11"),
                               class_rates(pred_test, "Three-input forest"))
## ---- robot-roc-operating-points ----
tables$rocpoints <- tibble(Rule = c("SMA11 fixed rule", "Forest majority, ties Down"),
  FPR = c(sum(sma_prediction == "Up" & !is_up), sum(pred_test == "Up" & !is_up)) / sum(!is_up),
  TPR = c(sum(sma_prediction == "Up" & is_up), sum(pred_test == "Up" & is_up)) / sum(is_up))
## ---- robot-financial-summary ----
tables$financialsummary <- bind_rows(
  summarize_path(paths$SMA11_LS, "SMA11", "Long/short"),
  summarize_path(paths$SMA11_LC, "SMA11", "Long/cash"),
  summarize_path(paths$Forest3_LS, "Three-input forest", "Long/short"),
  summarize_path(paths$Forest3_LC, "Three-input forest", "Long/cash"))

## ---- robot-reference-calculation ----
# The perfect direction uses the realized target return: a hindsight bound,
# not an available signal. A precisely unchanged session remains in cash.
reference_data <- evaluation |>
  mutate(direction = factor(if_else(return > 0, "Up", "Down"),
    levels = c("Down", "Up")))
reference_paths <- list(
  Long = make_path(reference_data, rep(1, nrow(evaluation)), trade_cost, short_cost_daily),
  Short = make_path(reference_data, rep(-1, nrow(evaluation)), trade_cost, short_cost_daily),
  Hindsight = make_path(reference_data, sign(evaluation$return), trade_cost, short_cost_daily))
tables$references <- bind_rows(lapply(names(reference_paths), function(name) {
  p <- reference_paths[[name]]
  tibble(Reference = name,
    Gross_percent = 100 * (tail(p$gross_wealth, 1) - 1),
    Net_percent = 100 * (tail(p$net_wealth, 1) - 1),
    Legs = sum(p$units_traded), Nights = 0L,
    Short_sessions = sum(p$position < 0),
    Net_drawdown_percent = 100 * max_drawdown(p$net_wealth))
})) |>
  bind_rows(tibble(Reference = "Buy and hold",
    Gross_percent = 100 * (tail(buyhold_path$gross_wealth, 1) - 1),
    Net_percent = 100 * (tail(buyhold_path$net_wealth, 1) - 1),
    Legs = 2L, Nights = nrow(evaluation) - 1L, Short_sessions = 0L,
    Net_drawdown_percent = 100 * max_drawdown(buyhold_path$net_wealth)))

## ---- robot-table-buyhold ----
tables$buyhold <- tibble(Quantity = c("Entry open (USD)", "Final close (USD)", "Dividend per share (USD)",
               "Price return (%)", "Gross with dividend (%)", "Net with dividend (%)"),
  Value = c(entry_open, tail(test$close, 1), sum(dividends_test$amount),
            100 * (tail(buyhold_path$price_wealth, 1) - 1),
            100 * (tail(buyhold_path$gross_wealth, 1) - 1),
            100 * (tail(buyhold_path$net_wealth, 1) - 1)))
## ---- robot-table-exposure ----
tables$exposure <- bind_rows(lapply(names(paths), function(name) {
  p <- paths[[name]]
  tibble(Policy = name, Long = sum(p$position == 1), Short = sum(p$position == -1),
         Cash = sum(p$position == 0), Trading_legs = sum(p$units_traded))
}))
## ---- robot-contrasting-days ----
contrast_dates <- as.Date(c("2024-11-12", "2025-01-16", "2025-01-31"))
tables$contrastingdays <- bind_rows(lapply(contrast_dates, function(date) {
  id <- match(date, test$date)
  tibble(Date = test$date[id], Robot = c("SMA11", "Three-input forest"),
         Position = c(sma_position[id], forest_position[id]),
         Market = rep(100 * test$return[id], 2),
         Net = c(100 * paths$SMA11_LS$net_return[id], 100 * paths$Forest3_LS$net_return[id]))
}))
## ---- robot-conditional-returns ----
tables$economic_by_direction <- bind_rows(lapply(c("SMA11_LS", "Forest3_LS"), function(name) {
  p <- paths[[name]]
  bind_rows(lapply(c("Down", "Up"), function(direction) {
    d <- p[p$direction == direction, ]
    tibble(Robot = if (name == "SMA11_LS") "SMA11" else "Three-input forest", Actual = direction,
           Sessions = nrow(d), Mean_net = 100 * mean(d$net_return),
           Sum_log_growth = sum(log1p(d$net_return)))
  }))
}))
## ---- robot-table-costs ----
tables$costs <- cost_assumptions

# Deterministic descriptive plots. No new simulations or models.
## ---- robot-plot-style ----
blue <- "#2266AA"; green <- "#1B7F51"; orange <- "#B54F00"; grey <- "#666666"
plots <- list()

## ---- robot-plot-evaluation-prices ----
plots$evaluation_prices <- ggplot(evaluation, aes(date, close)) +
  geom_line(color = blue, linewidth = .8) +
  scale_y_continuous(labels = scales::label_dollar()) +
  labs(x = NULL, y = "AAPL close (USD)") + robot_theme()

## ---- robot-plot-price-context ----
plots$price_context <- ggplot(prices, aes(date, close)) +
  annotate("rect", xmin = min(test$date), xmax = max(test$date), ymin = -Inf, ymax = Inf,
           fill = "#E6EEF7", alpha = .7) +
  geom_line(color = blue, linewidth = .65) +
  geom_vline(xintercept = min(test$date), linetype = 2, color = grey) +
  annotate("text", x = as.Date("2024-02-01"), y = 252, label = "300 training sessions", size = 3.4) +
  annotate("text", x = as.Date("2025-01-24"), y = 164,
           label = "100 evaluation\nsessions", size = 3.4, lineheight = .95) +
  scale_y_continuous(labels = scales::label_dollar()) +
  labs(x = NULL, y = "AAPL close (USD)") + robot_theme()

## ---- robot-plot-return-context ----
return_plot_data <- bind_rows(
  tibble(date = evaluation$date, Return = 100 * evaluation$close_return, Interval = "Close to close"),
  tibble(date = evaluation$date, Return = 100 * evaluation$overnight_return, Interval = "Previous close to open"),
  tibble(date = evaluation$date, Return = 100 * evaluation$return, Interval = "Open to close"))
return_plot_data$Interval <- factor(return_plot_data$Interval,
  levels = c("Close to close", "Previous close to open", "Open to close"))
plots$return_context <- ggplot(return_plot_data, aes(date, Return)) +
  geom_hline(yintercept = 0, color = grey, linewidth = .3) +
  geom_col(aes(fill = Return > 0), width = 1, show.legend = FALSE) +
  scale_fill_manual(values = c(orange, green)) +
  facet_wrap(~Interval, ncol = 1) + labs(x = NULL, y = "Daily return (%)") + robot_theme()

## ---- robot-plot-return-density ----
density_data <- tibble(Return = 100 * evaluation$return)
normal_grid <- seq(min(density_data$Return), max(density_data$Return), length.out = 600L)
normal_density <- tibble(Return = normal_grid,
  Density = dnorm(normal_grid, mean(density_data$Return), sd(density_data$Return)))
plots$return_density <- ggplot(density_data, aes(Return)) +
  geom_density(aes(color = "Empirical kernel density"), linewidth = .8) +
  geom_line(data = normal_density, aes(Return, Density, color = "Normal, same mean and SD"), linewidth = .8) +
  scale_color_manual(values = c("Empirical kernel density" = blue, "Normal, same mean and SD" = orange)) +
  labs(x = "Open-to-close return (%)", y = "Density (per percentage point)") + robot_theme()

## ---- robot-sma-window ----
# Crop only after constructing SMA11 and the signals on the complete history.
# The interval illustrates repeated directions, crossings, successes and errors.
sma_window <- sma_data |>
  mutate(position = sma_position, Prediction = as.character(sma_prediction),
         Correct = Prediction == as.character(direction)) |>
  filter(date >= as.Date("2025-01-27"), date <= as.Date("2025-02-28")) |>
  mutate(Session = row_number(), Decision = if_else(position > 0, "B", "S"),
         Outcome_color = if_else(Correct, "#19743B", "#C52A32"),
         Label_price = close_lag1 + if_else(position > 0, 1.8, -1.8))
stopifnot(nrow(sma_window) == 24L,
          all(sma_window$signal_date < sma_window$date))

## ---- robot-sma-operations ----
sma_operation_ids <- match(sma_window$date, paths$SMA11_LS$date)
tables$sma_operations <- sma_window |>
  transmute(Information_date = signal_date, Execution_date = date,
    Previous_close = close_lag1, Previous_SMA11 = sma11_lag1,
    Difference = close_lag1 - sma11_lag1, Signal = Decision,
    Open = open, Close = close, Move = close - open,
    Gross_percent = 100 * paths$SMA11_LS$gross_return[sma_operation_ids],
    Net_percent = 100 * paths$SMA11_LS$net_return[sma_operation_ids], Correct)

## ---- robot-forest-window ----
forest_ids <- match(sma_window$date, test$date)
forest_window <- test[forest_ids, ] |>
  mutate(Session = sma_window$Session,
    Up_votes = votes_test[forest_ids, "Up"],
    Total_votes = rowSums(votes_test[forest_ids, , drop = FALSE]),
    Up_fraction = Up_votes / Total_votes,
    Decision = if_else(Up_fraction > 0.5, "B", "S"),
    Correct = as.character(pred_test[forest_ids]) == as.character(direction),
    Outcome_color = if_else(Correct, "#19743B", "#C52A32"))
stopifnot(identical(forest_window$date, sma_window$date),
          identical(forest_window$signal_date, sma_window$signal_date),
          all(forest_window$signal_date < forest_window$date),
          all(forest_window$Decision == ifelse(forest_position[forest_ids] > 0, "B", "S")))

## ---- robot-historical-forest-operations ----
tables$forest_operations <- forest_window |>
  transmute(Information_date = signal_date, Execution_date = date,
    Up_votes, Total_votes, Up_fraction, Signal = Decision,
    Open = open, Close = close, Move = close - open,
    Gross_percent = 100 * paths$Forest3_LS$gross_return[forest_ids],
    Net_percent = 100 * paths$Forest3_LS$net_return[forest_ids], Correct)
## ---- robot-plot-sma11 ----
sma_lines <- bind_rows(
  tibble(Session = sma_window$Session, Value = sma_window$close_lag1, Series = "Previous close"),
  tibble(Session = sma_window$Session, Value = sma_window$sma11_lag1, Series = "Previous SMA11"))
axis_rows <- c(1L, 5L, 9L, 13L, 17L, 21L, 24L)
plots$sma11 <- ggplot(sma_lines, aes(Session, Value, color = Series)) +
  geom_line(linewidth = .75) +
  geom_label(data = sma_window,
    aes(Session, Label_price, label = Decision),
    color = sma_window$Outcome_color, fill = "white", size = 3.7,
    fontface = "bold", linewidth = 0, label.padding = grid::unit(.08, "lines"),
    inherit.aes = FALSE, show.legend = FALSE) +
  scale_color_manual(values = c("Previous close" = grey, "Previous SMA11" = blue)) +
  scale_x_continuous(breaks = axis_rows,
    labels = format(sma_window$signal_date[axis_rows], "%d %b"),
    sec.axis = dup_axis(name = "Execution session (open to close)",
      labels = format(sma_window$date[axis_rows], "%d %b"))) +
  scale_y_continuous(labels = scales::label_dollar(), expand = expansion(mult = .1)) +
  labs(x = "Information date (completed close)", y = "Price (USD)",
    caption = "B = long; S = short. Green = correct direction; red = incorrect direction.") +
  robot_theme() + theme(plot.caption = element_text(size = 9.1, hjust = 0))

## ---- robot-plot-forest-window ----
plots$forest_window <- ggplot(forest_window, aes(Session, Up_fraction)) +
  geom_hline(yintercept = .5, color = "#777777", alpha = .4, linewidth = .7) +
  geom_line(color = "#777777", alpha = .4, linewidth = .55) +
  geom_label(aes(label = Decision), color = forest_window$Outcome_color,
    fill = "white", size = 3.7, fontface = "bold", linewidth = 0,
    label.padding = grid::unit(.08, "lines")) +
  scale_x_continuous(breaks = axis_rows,
    labels = format(forest_window$signal_date[axis_rows], "%d %b"),
    sec.axis = dup_axis(name = "Execution session (open to close)",
      labels = format(forest_window$date[axis_rows], "%d %b"))) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, .25),
    labels = scales::label_percent(accuracy = 1)) +
  labs(x = "Information date (completed close)", y = "Fraction of Up votes",
    caption = "B if Up votes > 50%; otherwise S. Green = correct direction; red = incorrect.") +
  robot_theme() + theme(plot.caption = element_text(size = 9.1, hjust = 0))

## ---- robot-plot-wealth ----
wealth_data <- bind_rows(lapply(c("SMA11_LS", "Forest3_LS", "Buy and hold"), function(name) {
  p <- if (name == "Buy and hold") buyhold_path else paths[[name]]
  label <- c(SMA11_LS = "SMA11", Forest3_LS = "Three-input forest",
             "Buy and hold" = "Buy and hold")[[name]]
  p <- add_initial_wealth(p, c("gross_wealth", "net_wealth"))
  bind_rows(tibble(date = p$date, Wealth = p$gross_wealth, Robot = label, View = "Gross"),
            tibble(date = p$date, Wealth = p$net_wealth, Robot = label, View = "Net"))
}))
wealth_data$View <- factor(wealth_data$View, levels = c("Gross", "Net"))
wealth_colors <- c("SMA11" = orange, "Three-input forest" = blue, "Buy and hold" = grey)
plots$wealth_gross_net <- ggplot(wealth_data,
  aes(date, Wealth, color = Robot, alpha = View)) +
  geom_hline(yintercept = 1, color = "grey80", linewidth = .3) +
  geom_line(data = filter(wealth_data, View == "Gross"), linewidth = .9) +
  geom_line(data = filter(wealth_data, View == "Net"), linewidth = .9) +
  scale_color_manual(values = wealth_colors) +
  scale_alpha_manual(values = c("Gross" = .36, "Net" = 1)) +
  scale_y_continuous(breaks = scales::breaks_width(.1)) +
  labs(x = NULL, y = "Wealth from 1") + robot_theme() + theme(legend.box = "vertical") +
  guides(color = guide_legend(nrow = 1, order = 1,
           override.aes = list(alpha = 1, linewidth = .9)),
         alpha = guide_legend(nrow = 1, order = 2,
           override.aes = list(color = "grey25", linewidth = .9)))

## ---- robot-plot-policy ----
policy_data <- bind_rows(lapply(c("SMA11_LS", "SMA11_LC", "Forest3_LS", "Forest3_LC"), function(name) {
  p <- add_initial_wealth(paths[[name]], "net_wealth")
  tibble(date = p$date, Wealth = p$net_wealth,
         Robot = if (grepl("^SMA", name)) "SMA11" else "Three-input forest",
         Policy = if (grepl("LS$", name)) "Long/short" else "Long/cash")
}))
policy_data$Policy <- factor(policy_data$Policy, levels = c("Long/short", "Long/cash"))
plots$policy_wealth <- ggplot(policy_data,
  aes(date, Wealth, color = Robot, alpha = Policy)) +
  geom_hline(yintercept = 1, color = "grey80", linewidth = .3) +
  geom_line(data = filter(policy_data, Policy == "Long/cash"), linewidth = .9) +
  geom_line(data = filter(policy_data, Policy == "Long/short"), linewidth = .9) +
  scale_color_manual(values = c("SMA11" = orange, "Three-input forest" = blue)) +
  scale_alpha_manual(values = c("Long/short" = 1, "Long/cash" = .36)) +
  scale_y_continuous(breaks = scales::breaks_width(.05)) +
  labs(x = NULL, y = "Net wealth from 1") + robot_theme() +
  guides(color = guide_legend(nrow = 1, order = 1,
           override.aes = list(alpha = 1, linewidth = .9)),
         alpha = guide_legend(nrow = 1, order = 2,
           override.aes = list(color = "grey25", linewidth = .9)))

## ---- robot-plot-roc ----
plots$roc <- ggplot(roc_data, aes(FPR, TPR)) +
  geom_abline(slope = 1, intercept = 0, color = "grey60", linetype = 2) +
  geom_path(color = blue, linewidth = .8) +
  geom_point(data = tables$rocpoints, aes(FPR, TPR, shape = Rule), size = 3, color = "black") +
  scale_shape_manual(values = c("SMA11 fixed rule" = 17, "Forest majority, ties Down" = 16)) +
  coord_equal(xlim = c(0, 1), ylim = c(0, 1)) +
  labs(x = "False-positive rate (1 - specificity)", y = "True-positive rate (sensitivity)",
       subtitle = roc_subtitle(auc)) + robot_theme() +
  theme(legend.position = "right") + guides(shape = guide_legend(ncol = 1))

## ---- robot-fixed-signal-supplements ----
supplements <- robot_fixed_signal_supplements(paths)
tables$gini_candidates <- gini_candidates
for (name in names(supplements)) tables[[name]] <- supplements[[name]]
stopifnot(abs(tables$base_cost_check$SMA11_net_percent[1] -
                100 * (tail(paths$SMA11_LS$net_wealth, 1) - 1)) < 1e-11,
          abs(tables$base_cost_check$Forest_net_percent[1] -
                100 * (tail(paths$Forest3_LS$net_wealth, 1) - 1)) < 1e-11)

## ---- robot-drawdown-calculation ----
drawdown_examples <- bind_rows(
  drawdown_detail(paths$SMA11_LS, "SMA11"),
  drawdown_detail(paths$Forest3_LS, "Three-input forest"))
tables$drawdown_examples <- drawdown_examples

## ---- robot-concentration-calculation ----
sma_concentration <- concentration_detail(paths$SMA11_LS)
forest_concentration <- concentration_detail(paths$Forest3_LS)
concentration <- tibble(
  Neutralized_days = sma_concentration$Neutralized_days,
  SMA11_remaining_percent = sma_concentration$Remaining_percent,
  Forest_remaining_percent = forest_concentration$Remaining_percent,
  SMA11_positive_log_share_percent = sma_concentration$Positive_log_share_percent,
  Forest_positive_log_share_percent = forest_concentration$Positive_log_share_percent)
tables$concentration <- concentration

## ---- robot-final-checks ----
checks <- list(new_fits = 1L, seed = 13L, ntree = 500L, mtry = 2L, nodesize = 1L,
  train_n = nrow(train), test_n = nrow(test),
  train_start = as.character(min(train$date)), train_end = as.character(max(train$date)),
  test_start = as.character(min(test$date)), test_end = as.character(max(test$date)),
  prefix_checks = checked_prefixes,
  reference_feature_cells_identical = nrow(model_data) * length(fields),
  reference_votes_identical = TRUE, reference_LS_paths_identical = TRUE,
  vote_ties = sum(votes_test[, "Up"] == votes_test[, "Down"]),
  actual_tree = tree_trace$tree, terminal_node = tree_trace$terminal_node,
  actual_tree_vote_verified = tree_trace$vote,
  auc = auc, data_updated = FALSE, daily_refits = FALSE)
stopifnot(identical(as.integer(table(test$direction)), c(42L, 58L)),
          sum(pred_test == test$direction) == 63L,
          sum(sma_prediction == test$direction) == 62L,
          abs(auc - 0.611863711001642) < 1e-14)

## ---- robot-four-policy-extension ----
source(file.path(res_module_dir, "four-policies.R"), local = TRUE)

## ---- robot-position-diagnostics ----
source(file.path(res_module_dir, "position-diagnostics.R"), local = TRUE)
