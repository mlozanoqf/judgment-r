# Optional live catalogue; the reference snapshot is never overwritten.
# From the project folder: Rscript --vanilla chapters/introduction/download-data.R [new-dir]
local({
 args<-commandArgs(trailingOnly=TRUE)
 source('chapters/introduction/setup.R',local=TRUE)
 target<-if(length(args))args[1] else file.path(introduction_dir,'refreshed',format(Sys.time(),'%Y%m%dT%H%M%S',tz='UTC'))
 if(dir.exists(target)&&length(list.files(target,all.files=TRUE,no..=TRUE)))stop('Choose a new empty directory.')
 dir.create(target,recursive=TRUE,showWarnings=FALSE)
 options(HTTPUserAgent='Mozilla/5.0',download.file.method='libcurl')
 R_packages<-available.packages(filters='duplicates',repos='https://cran.rstudio.com')
 stopifnot(nrow(R_packages)>0)
 saveRDS(R_packages,file.path(target,'cran-available-packages.rds'),version=3)
 writeLines(paste(nrow(R_packages),'packages; retrieved UTC',format(Sys.time(),tz='UTC',usetz=TRUE)),file.path(target,'retrieval.txt'))
})
