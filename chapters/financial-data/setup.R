# Run from the project folder in a fresh R session.
financial_data_dir <- local({
 paths <- vapply(sys.frames(), function(frame) if(is.null(frame$ofile)) "" else as.character(frame$ofile)[1], character(1))
 dirname(normalizePath(tail(paths[nzchar(paths)],1),mustWork=TRUE))
})
for(package in c("tidyquant","dplyr","tidyr","ggplot2","quantmod","lubridate"))
 suppressPackageStartupMessages(library(package,character.only=TRUE))
market_input_dir <- Sys.getenv("JUDGMENT_MARKET_DATA_DIR",unset=file.path(financial_data_dir,"data"))
market_input_manifest <- jsonlite::read_json(file.path(market_input_dir,"provenance.json"),simplifyVector=TRUE)
read_market_input <- function(name) {
 path <- file.path(market_input_dir,paste0(name,".rds"))
 expected<-market_input_manifest$inputs$sha256[market_input_manifest$inputs$file==basename(path)]
 stopifnot(length(expected)==1L,identical(digest::digest(file=path,algo="sha256"),expected))
 readRDS(path)
}
market_charts <- list()
source(file.path(financial_data_dir, "indicators.R"), local = TRUE)
