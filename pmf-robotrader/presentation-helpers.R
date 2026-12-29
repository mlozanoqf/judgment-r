# Descriptive summaries of existing accounts; execution and signals are unchanged.
## ---- robot-completed-position-helper ----
completed_positions <- function(account) {
  p <- account$lots
  p$Allocation <- p$Entry_notional + p$Entry_fee
  p$Return_percent <- 100 * p$PnL / p$Allocation
  p$Outcome <- ifelse(abs(p$Return_percent) <= 1e-10, "Zero",
    ifelse(p$Return_percent > 0, "Gain", "Loss"))
  p
}

## ---- robot-position-summary-helper ----
position_summary <- function(account) {
  p <- completed_positions(account)
  count <- function(side, outcome) sum(p$Side == side & p$Outcome == outcome)
  data.frame(Configuration = account$label, Positions = nrow(p),
    Mean_net_percent = mean(p$Return_percent), Mean_sessions = mean(p$Sessions),
    Long_gain = count(1, "Gain"), Long_loss = count(1, "Loss"), Long_zero = count(1, "Zero"),
    Short_gain = count(-1, "Gain"), Short_loss = count(-1, "Loss"), Short_zero = count(-1, "Zero"))
}

## ---- robot-held-window-helper ----
held_signal_window <- function(pair, input, signal, dates) {
  stopifnot(all(signal %in% c(-1, 1)))
  i <- match(dates, input$date)
  d <- pair$gross$daily[i, ]
  lots <- completed_positions(pair$gross)
  # Latest actual entry at or before this opening, not a reset at the window.
  k <- findInterval(as.numeric(dates), as.numeric(as.Date(lots$Entry_date)))
  p <- lots[k, ]
  opening <- as.Date(p$Entry_date) == dates
  verified <- as.Date(p$Exit_date) <= max(input$date)
  outcome <- ifelse(!opening, "Maintain", ifelse(verified, p$Outcome, "Unclosed"))
  data.frame(Session = seq_along(i), Information_date = input$signal_date[i],
    Execution_date = dates, Target = ifelse(signal[i] > 0, "B", "S"),
    Action = ifelse(!opening, "Maintain", ifelse(d$Old_shares == 0, "Open", "Reverse")),
    Lot = p$ID, Entry_date = as.Date(p$Entry_date), Exit_date = as.Date(p$Exit_date),
    Exit_when = p$Exit_when, Exit_after_window = as.Date(p$Exit_date) > max(dates),
    Sample_end = p$Exit_when == "close" & as.Date(p$Exit_date) == max(input$date),
    Gross_position_percent = ifelse(verified, p$Return_percent, NA_real_), Outcome = outcome,
    Color = unname(c(Gain = "#19743B", Loss = "#C52A32", Zero = "#0072B2",
      Maintain = "#AAAAAA", Unclosed = "#666666")[outcome]),
    Opacity = ifelse(opening, 1, .4))
}

## ---- robot-held-letters-plot-helper ----
held_letters_plot <- function(window, sma = FALSE) {
  ticks <- c(1L, 5L, 9L, 13L, 17L, 21L, nrow(window))
  if (sma) {
    lines <- bind_rows(data.frame(Session = window$Session,
      Value = window$Previous_close, Series = "Previous close"),
      data.frame(Session = window$Session, Value = window$Previous_SMA11,
        Series = "Previous SMA11"))
    window$Y <- window$Previous_close + ifelse(window$Target == "B", 1.8, -1.8)
    p <- ggplot(lines, aes(Session, Value, color = Series)) + geom_line(linewidth = .75) +
      scale_color_manual(values = c("Previous close" = "#666666", "Previous SMA11" = "#2266AA")) +
      scale_y_continuous(labels = scales::label_dollar(), expand = expansion(mult = .1)) +
      labs(y = "Price (USD)")
  } else {
    window$Y <- window$Up_fraction
    p <- ggplot() + geom_hline(yintercept = .5, color = "grey50", alpha = .35, linewidth = .6) +
      geom_line(data = window, aes(Session, Up_fraction), color = "grey50", alpha = .3, linewidth = .55) +
      scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, .25),
        labels = scales::label_percent(accuracy = 1)) + labs(y = "Fraction of Up votes")
  }
  p + geom_label(data = window, aes(Session, Y, label = Target, alpha = Opacity),
      color = window$Color, fill = "white", size = 3.7, fontface = "bold", linewidth = 0,
      label.padding = grid::unit(.08, "lines"), inherit.aes = FALSE, show.legend = FALSE) +
    scale_alpha_identity() +
    scale_x_continuous(breaks = ticks, labels = format(window$Information_date[ticks], "%d %b"),
      sec.axis = dup_axis(name = "Execution opening", labels = format(window$Execution_date[ticks], "%d %b"))) +
    labs(x = "Information date (completed close)",
      caption = "B = long; S = short. Gray = keep shares; green/red = gross position gain/loss.\nBlue = zero gross result. Entry colors are known only after the position closes.") +
    robot_theme() + theme(plot.caption = element_text(size = 9.1, hjust = 0))
}

## ---- robot-tree-diagram-helper ----
# Diagram of the actual fitted tree. Omitted branches keep their root IDs.
tree_diagram_data <- function(fit, input, tree_index = 8L, collapse = TRUE) {
  tree <- randomForest::getTree(fit, k = tree_index, labelVar = TRUE)
  path <- trace_tree(fit, input, tree_index)$nodes$Node
  leaf_count <- function(n) if(tree$status[n] == -1) 1L else
    leaf_count(tree[n, 'left daughter']) + leaf_count(tree[n, 'right daughter'])
  short <- c(distance11_lag1 = 'Distance', intraday_return_lag1 = 'Prior return',
    relative_volume20_lag1 = 'Relative volume')
  nodes <- list(); edges <- list(); next_x <- 0L
  visit <- function(n, depth) {
    omitted <- collapse && !n %in% path && tree$status[n] != -1
    terminal <- tree$status[n] == -1
    if (omitted || terminal) {
      next_x <<- next_x + 1L; x <- next_x
    } else {
      a <- visit(tree[n, 'left daughter'], depth+1L)
      b <- visit(tree[n, 'right daughter'], depth+1L)
      x <- mean(c(a,b))
      for (side in c('left','right')) {
        child <- tree[n, paste(side,'daughter')]
        edges[[length(edges)+1L]] <<- data.frame(From=n, To=child,
          On_path=n %in% path && child %in% path,
          Branch=if(side=='left') 'left: <=' else 'right: >')
      }
    }
    label <- if(omitted) paste0('Subtree ',n,'\n',leaf_count(n),' terminal nodes') else
      if(terminal)paste0('Node ',n,'\nVote ',tree$prediction[n]) else
        paste0('Node ',n,'\n',short[[as.character(tree[n,'split var'])]],
          ' <= ',formatC(tree[n,'split point'],format='f',digits=6))
    nodes[[length(nodes)+1L]] <<- data.frame(Node=n,x=x,y=-depth,
      Label=label,On_path=n %in% path,Collapsed=omitted)
    x
  }
  visit(1L,0L)
  v<-bind_rows(nodes);e<-bind_rows(edges)
  e$x<-v$x[match(e$From,v$Node)];e$y<-v$y[match(e$From,v$Node)]
  e$xend<-v$x[match(e$To,v$Node)];e$yend<-v$y[match(e$To,v$Node)]
  list(nodes=v,edges=e,total_nodes=nrow(tree),total_leaves=sum(tree$status==-1),
    tree=tree_index,path=path)
}
plot_tree_diagram <- function(x) {
  ggplot() + geom_segment(data=x$edges,
    aes(x=x,y=y-.12,xend=xend,yend=yend+.18,color=On_path),linewidth=.6,
    arrow=grid::arrow(length=grid::unit(.07,'in'))) +
    geom_label(data=x$nodes,aes(x,y,label=Label,color=On_path),
      fill='white',size=3,lineheight=.95,label.padding=grid::unit(.16,'lines'),linewidth=.35) +
    geom_label(data=x$edges,aes(x=.5*(x+xend),y=.5*(y+yend),label=Branch,color=On_path),
      size=2.7,fill='white',linewidth=0,label.padding=grid::unit(.08,'lines')) +
    scale_color_manual(values=c('FALSE'='#AAAAAA','TRUE'='#2266AA'),guide='none') +
    scale_x_continuous(expand=expansion(add=.6)) +
    scale_y_continuous(expand=expansion(add=c(.3,.4))) +
    theme_void() + theme(plot.margin=ggplot2::margin(10,18,10,18),
      plot.background=element_rect(fill="white",color=NA))
}

## ---- robot-plot-labels ----
gini_strip <- function(cut, weight) {
  relation <- ifelse(weight == round(weight, 6), "=", "\u2248")
  sprintf("Cut = %+.2f%%    Weighted Gini %s %.6f", cut, relation, weight)
}
roc_subtitle <- function(auc) sprintf("Forest AUC \u2248 %.4f", auc)
