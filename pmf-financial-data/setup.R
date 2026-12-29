# Run from companion-r in a fresh R session.
pmf_data_chapter_dir <- local({
 paths <- vapply(sys.frames(), function(frame) if(is.null(frame$ofile)) "" else as.character(frame$ofile)[1], character(1))
 dirname(normalizePath(tail(paths[nzchar(paths)],1),mustWork=TRUE))
})
for(package in c("tidyquant","dplyr","tidyr","ggplot2","quantmod","lubridate"))
 suppressPackageStartupMessages(library(package,character.only=TRUE))
pmf_data_dir <- Sys.getenv("PMF_DATA_DIR",unset=file.path(pmf_data_chapter_dir,"data"))
pmf_input_manifest <- jsonlite::read_json(file.path(pmf_data_dir,"provenance.json"),simplifyVector=TRUE)
pmf_read_input <- function(name) {
 path <- file.path(pmf_data_dir,paste0(name,".rds"))
 expected<-pmf_input_manifest$inputs$sha256[pmf_input_manifest$inputs$file==basename(path)]
 stopifnot(length(expected)==1L,identical(digest::digest(file=path,algo="sha256"),expected))
 readRDS(path)
}
pmf_plots <- list()
source(file.path(pmf_data_chapter_dir, "indicators.R"), local = TRUE)
