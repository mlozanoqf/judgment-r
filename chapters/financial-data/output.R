collect_market_results <- function(envir) {
 objects<-c("aapl_stock_prices","SP","aapl_diff","highest_change","when","top","aapl_prices","FANG","wti_price_usd","employment_series","recession_dates","nonfarm_payrolls","employment_growth","AAPL","AAPL_recent","exchange_rate")
 objects <- c(objects, "technical_indicators", "technical_reading",
              "payroll_releases", "available_payroll")
 mget(objects,envir=envir,inherits=FALSE)
}
save_market_results <- function(envir, directory, figures=TRUE) {
 dir.create(directory,recursive=TRUE,showWarnings=FALSE)
 x<-collect_market_results(envir)
 saveRDS(x,file.path(directory,"results.rds"),version=3)
 for(name in names(x)) if(is.data.frame(x[[name]]))write.csv(x[[name]],file.path(directory,paste0(name,".csv")),row.names=FALSE)
 # Complete monthly aggregation and indicator values, independently of book display.
 monthly <- get("FANG",envir) |> group_by(symbol) |>
  tq_transmute(select=adjusted,mutate_fun=to.monthly,indexAt="lastof")
 write.csv(monthly,file.path(directory,"FANG_monthly.csv"),row.names=FALSE)
 market<-get("AAPL",envir)
 indicators<-data.frame(date=market$date,SMA30=TTR::SMA(market$close,30),TTR::BBands(market[,c("high","low","close")],n=30,sd=2))
 write.csv(indicators,file.path(directory,"apple_indicators.csv"),row.names=FALSE)
 if(figures)for(name in names(get("market_charts",envir)))
  ggsave(file.path(directory,paste0(name,".png")),get("market_charts",envir)[[name]],width=6,height=4,dpi=180)
 writeLines(capture.output(sessionInfo()),file.path(directory,"session-info.txt"))
 invisible(x)
}
