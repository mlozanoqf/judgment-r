# Extract pinned Debian COIN runtime and headers into a private prefix.
local({
 prefix<-commandArgs(TRUE)[1];stopifnot(nzchar(prefix));dir.create(prefix,recursive=TRUE,showWarnings=FALSE)
 options(HTTPUserAgent='Mozilla/5.0',download.file.method='libcurl',timeout=180)
 records<-jsonlite::read_json('environment/integration-debian-system.json')
 for(record in records){file<-file.path(tempdir(),record$file);download.file(record$url,file,mode='wb',quiet=TRUE)
  stopifnot(identical(digest::digest(file=file,algo='sha256'),record$sha256))
  stopifnot(system2('dpkg-deb',c('-x',shQuote(file),shQuote(prefix)))==0)
 }
 cat('Pinned COIN runtime and headers extracted into',prefix,'\n')
})
