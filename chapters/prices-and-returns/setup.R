res_module_dir <- local({
 paths<-vapply(sys.frames(),function(frame)if(is.null(frame$ofile))""else as.character(frame$ofile)[1],character(1))
 dirname(normalizePath(tail(paths[nzchar(paths)],1),mustWork=TRUE))
})
library(tidyquant)
library(ggplot2)
library(dplyr)
library(lubridate)
source(file.path(res_module_dir,"..","..", "support","figure-theme.R"),local=TRUE)
source(file.path(res_module_dir,"..","..", "support","results-runtime.R"),local=TRUE)
res_init("prices-and-returns",res_module_dir,environment())
source(file.path(res_module_dir,"helpers.R"),local=TRUE)
equity_history <- read_equity_history(file.path(res_module_dir, "data"))
equity_prices <- equity_history |> filter(date >= as.Date("2021-01-01"))
res_result_names <- c("AMZN_arith_mean_retun","AMZN_cum_percentage","AMZN_cum_usd","AMZN_geom_mean_retun","equity_annual_cum_returns","equity_annual_returns","equity_daily","equity_daily_all","equity_monthly","equity_monthly_all","equity_monthly_cum_returns","equity_monthly_returns","equity_stats","assets","investment","less_risky","more_risky","equity_prices")

res_result_names <- unique(c(res_result_names, "equity_history", "amzn_yearly",
                             "google_mean_precision", "simulated_sample_means",
                             "scenario_return_moments", "equity_drawdowns"))
