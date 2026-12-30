# From the project root, after restoring the base and econometrics environment.
local({
 args<-commandArgs(TRUE);target<-if(length(args))args[1]else .libPaths()[1]
 dir.create(target,recursive=TRUE,showWarnings=FALSE);.libPaths(c(target,.libPaths()))
 options(HTTPUserAgent='Mozilla/5.0',download.file.method='libcurl',timeout=180)
 inventory<-read.delim('environment/integration-additional-sources.tsv',stringsAsFactors=FALSE)
 todo<-inventory$Package[!vapply(seq_len(nrow(inventory)),function(i)requireNamespace(inventory$Package[i],quietly=TRUE)&&identical(packageDescription(inventory$Package[i],fields="Version"),inventory$Version[i]),logical(1))]
 records<-list()
 for(package in todo) {
  row<-inventory[inventory$Package==package,];filename<-paste0(package,'_',row$Version,'.tar.gz');tarball<-file.path(tempdir(),filename)
  status<-try(download.file(row$URL,tarball,mode='wb',quiet=TRUE),silent=TRUE)
  if(inherits(status,'try-error')||status!=0)download.file(paste0('https://cran.rstudio.com/src/contrib/Archive/',package,'/',filename),tarball,mode='wb',quiet=TRUE)
  stopifnot(identical(digest::digest(file=tarball,algo='sha256'),row$SHA256))
  utils::untar(tarball,files=paste0(package,'/DESCRIPTION'),exdir=tempdir())
  description<-read.dcf(file.path(tempdir(),package,'DESCRIPTION'))
  fields<-intersect(colnames(description),c('Depends','Imports','LinkingTo'))
  deps<-trimws(gsub('\\s*\\([^)]*\\)','',unlist(strsplit(paste(description[,fields],collapse=','),','))))
  records[[package]]<-list(file=tarball,dependencies=setdiff(deps,c('','R')))
 }
 while(length(todo)) {
  ready<-todo[vapply(todo,function(package)!any(records[[package]]$dependencies%in%todo),logical(1))]
  if(!length(ready))stop('Unresolved dependency order: ',paste(todo,collapse=', '))
  for(package in ready) {
   previous<-Sys.getenv('PKG_CONFIG',unset=NA_character_)
   if(package=='Rsymphony')Sys.setenv(PKG_CONFIG='/bin/false')
   install.packages(records[[package]]$file,repos=NULL,type='source',lib=target)
   if(is.na(previous))Sys.unsetenv('PKG_CONFIG')else Sys.setenv(PKG_CONFIG=previous)
   stopifnot(identical(packageDescription(package,lib.loc=target,fields="Version"),inventory$Version[inventory$Package==package]))
  }
  todo<-setdiff(todo,ready)
 }
 cat('All 26 pinned integration additions are available.\n')
})
