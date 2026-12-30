# Descriptive additions after the same four accounts and fixed fit.
## ---- robot-position-records ----
position_records <- lapply(accounts, function(pair) completed_positions(pair$net))
tables$position_summary <- bind_rows(lapply(accounts, function(pair) position_summary(pair$net)))

## ---- robot-sma-held-window ----
sma_hold_window <- held_signal_window(accounts$SMA11_hold, account_data,
  sma_position, illustration_dates)
sma_ids <- match(illustration_dates, sma_data$date)
sma_hold_window$Previous_close <- sma_data$close_lag1[sma_ids]
sma_hold_window$Previous_SMA11 <- sma_data$sma11_lag1[sma_ids]
tables$sma_hold_actions <- sma_hold_window

## ---- robot-plot-sma-held-actions ----
plots$sma_hold_actions <- held_letters_plot(sma_hold_window, sma = TRUE)

## ---- robot-forest-held-window ----
forest_hold_window <- held_signal_window(accounts$Forest_hold, account_data,
  forest_position, illustration_dates)
held_ids <- match(illustration_dates, test$date)
forest_hold_window$Up_fraction <- votes_test[held_ids, 'Up'] /
  rowSums(votes_test[held_ids, , drop = FALSE])
tables$forest_hold_actions <- forest_hold_window

## ---- robot-plot-forest-held-actions ----
plots$forest_hold_actions <- held_letters_plot(forest_hold_window)

## ---- robot-plot-gini-cuts ----
gini_plot_data <- bind_rows(lapply(seq_len(nrow(gini_candidates)), function(i) {
  cut <- gini_candidates$Cut_percent[i]
  data.frame(Distance = 100*gini_data$Distance, Direction=gini_data$Direction,
    Cut=cut, Panel=gini_strip(cut, gini_candidates$Weighted_Gini[i]))
}))
gini_plot_data$Panel <- factor(gini_plot_data$Panel, levels = unique(gini_plot_data$Panel))
gini_cut_labels <- gini_plot_data |> distinct(Cut,Panel)
plots$gini_cuts <- ggplot(gini_plot_data, aes(Distance,0)) +
  geom_vline(data=gini_cut_labels,aes(xintercept=Cut),color='grey40',linewidth=.7) +
  geom_point(aes(color=Direction),size=3) +
  geom_text(aes(label=Direction,color=Direction),nudge_y=.22,size=3.3) +
  facet_wrap(~Panel,ncol=1) +
  scale_color_manual(values=c(Down='#B54F00',Up='#2266AA'),guide='none') +
  scale_x_continuous(breaks=-3:4,labels=function(x)paste0(x,'%')) +
  coord_cartesian(ylim=c(-.15,.6)) +
  labs(x='Distance to SMA11 (%)',y=NULL,
    caption='Each row shows the same eight observations. Values at or below the cut go left.') +
  robot_theme() + theme(axis.text.y=element_blank(),axis.ticks.y=element_blank(),
    panel.grid.major.y=element_blank(),plot.caption=element_text(size=9,hjust=0))

## ---- robot-tree8-diagram ----
tree8_data <- tree_diagram_data(fit_rf, test[1, fields], tree_index = 8L)
plots$tree8_route <- plot_tree_diagram(tree8_data)

## ---- robot-vote-display ----
vote_display <- data.frame(Date = example_dates,
  `Up votes` = votes_test[example_ids, 'Up'],
  `Down votes` = votes_test[example_ids, 'Down'],
  Position = sprintf('%+d', forest_position[example_ids]),
  `Stock return (%)` = 100 * test$return[example_ids], check.names = FALSE)
tables$vote_display <- vote_display

## ---- robot-confusion-display ----
tables$confusion_display <- tables$confusion |>
  transmute(Robot = if_else(Robot == "SMA11", "SMA11", "Random Forest"), Actual,
    `Predicted Down` = Predicted_Down, `Predicted Up` = Predicted_Up,
    `Recall (%)` = 100 * if_else(Actual == "Down", Predicted_Down, Predicted_Up) / Total)
