# Optional new primary-provider responses; reference inputs remain untouched.
# From the project folder: Rscript --vanilla chapters/financial-data/download-data.R [new-dir]
local({
 args<-commandArgs(trailingOnly=TRUE)
 source('chapters/financial-data/setup.R',local=TRUE)
 source('chapters/financial-data/download-recipes.R',local=TRUE)
 target<-if(length(args))args[1] else file.path(financial_data_dir,'refreshed',format(Sys.time(),'%Y%m%dT%H%M%S',tz='UTC'))
 if(dir.exists(target)&&length(list.files(target,all.files=TRUE,no..=TRUE)))stop('Choose a new empty directory.')
 dir.create(target,recursive=TRUE,showWarnings=FALSE)
 options(HTTPUserAgent='Mozilla/5.0',download.file.method='libcurl',timeout=120)
 for(name in names(original_tq_requests)) {
  value<-eval(original_tq_requests[[name]],envir=environment())
  stopifnot(is.data.frame(value),nrow(value)>0)
  saveRDS(value,file.path(target,paste0(gsub('_','-',name,fixed=TRUE),'.rds')),version=3)
 }
 wti<-original_wti_request()
 saveRDS(wti,file.path(target,'wti.rds'),version=3)
 # Approved substitute; no fill of weekends or missing release days.
 exchange_rate<-quantmod::getSymbols('DEXMXUS',src='FRED',auto.assign=FALSE)
 exchange_rate<-na.omit(exchange_rate[paste(Sys.Date()-179,Sys.Date(),sep='/')])
 stopifnot(nrow(exchange_rate)>0)
 saveRDS(exchange_rate,file.path(target,'exchange-rate.rds'),version=3)
 files<-list.files(target,pattern='\\.rds$',full.names=TRUE)
 inputs<-lapply(files,function(file)list(file=basename(file),sha256=digest::digest(file=file,algo='sha256')))
 jsonlite::write_json(list(retrieved_at_utc=format(Sys.time(),tz='UTC',usetz=TRUE),user_agent='Mozilla/5.0',inputs=inputs),
   file.path(target,'provenance.json'),auto_unbox=TRUE,pretty=TRUE)
 cat('New inputs saved in',normalizePath(target),'\n')
})
