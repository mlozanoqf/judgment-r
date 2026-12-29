# Shared calculation/output support. No manuscript, LaTeX or PDF book tooling.
res_init <- function(module, directory, envir) {
 assign('res_module',module,envir);assign('res_directory',directory,envir)
 assign('res_mode',Sys.getenv('RESULTS_MODE',unset='replay'),envir)
 assign('res_output_dir',Sys.getenv('RESULTS_OUTPUT_DIR',unset=file.path(directory,'output')),envir)
 dir.create(get('res_output_dir',envir),recursive=TRUE,showWarnings=FALSE)
 assign('res_input_dir',file.path(directory,'data'),envir)
 dir.create(file.path(directory,'data'),recursive=TRUE,showWarnings=FALSE)
 assign('res_inputs',list(),envir);assign('res_outputs',list(),envir);assign('res_tables',list(),envir);assign('res_plots',list(),envir)
 assign('res_input_index',0L,envir)
 assign('res_crypto_index',0L,envir)
 if(module=='pmf-blockchain'){assign('rsa_keygen',res_rsa_keygen,envir);assign('rsa_encrypt',res_rsa_encrypt,envir)}
 seedfile<-file.path(directory,'data','initial-rng-state.rds')
 if(get('res_mode',envir)=='record') {
  if(!exists('.Random.seed',.GlobalEnv,inherits=FALSE))invisible(runif(1))
  if(!file.exists(seedfile))saveRDS(get('.Random.seed',.GlobalEnv),seedfile,version=3)
  else assign('.Random.seed',readRDS(seedfile),.GlobalEnv)
 } else if(file.exists(seedfile))assign('.Random.seed',readRDS(seedfile),.GlobalEnv)
 # Capture source kable payloads before any HTML/LaTeX presentation.
 assign('kable',res_kable,envir);assign('kable_styling',res_identity,envir)
 for(name in c('add_header_above','column_spec','row_spec','footnote','pack_rows','scroll_box'))assign(name,res_identity,envir)
 # Preserve source tq_get calls; default replay verifies the recorded response.
 if(requireNamespace('tidyquant',quietly=TRUE))assign('tq_get',res_tq_get,envir)
}
res_identity <- function(x,...)invisible(x)
res_kable <- function(x,caption=NULL,...) {
 key<-sprintf('%s-table-%02d',res_module,length(res_tables)+1L)
 res_tables[[key]]<<-list(data=x,caption=caption,arguments=list(...),block=res_current_block)
 invisible(x)
}
res_capture <- function(id,x) {
 observed<-withVisible(x);value<-observed$value
 if(!isTRUE(observed$visible)||is.null(value))return(invisible(value))
 if(inherits(value,'ggplot'))ggplot2::ggsave(file.path(res_output_dir,paste0(id,'.png')),value,width=7,height=4.5,dpi=180)
 res_outputs[[id]]<<-list(value=value,block=res_current_block)
 invisible(value)
}
res_tq_get <- function(...) {
 args<-list(...);res_input_index<<-res_input_index+1L
 name<-sprintf('provider-%02d.rds',res_input_index);file<-file.path(res_input_dir,name)
 if(res_mode=='record'&&!file.exists(file)) {
  x<-do.call(tidyquant::tq_get,args)
  if(!is.data.frame(x)||!nrow(x))stop('Provider returned no observations: ',name)
  saveRDS(x,file,version=3)
  res_inputs[[name]]<<-list(file=name,arguments=args,sha256=digest::digest(file=file,algo='sha256'))
  jsonlite::write_json(res_inputs,file.path(res_input_dir,'provider-manifest.json'),auto_unbox=TRUE,pretty=TRUE)
 } else {
  manifest<-jsonlite::read_json(file.path(res_input_dir,'provider-manifest.json'),simplifyVector=FALSE)
  expected<-manifest[[name]]$sha256
  stopifnot(identical(digest::digest(file=file,algo='sha256'),expected))
  x<-readRDS(file)
 }
 x
}
res_plot_begin <- function(id) {
 if(!isTRUE(getOption('knitr.in.progress')))png(file.path(res_output_dir,paste0(id,'.png')),width=1200,height=800,res=180)
}
res_plot_end <- function(id,value) {
 res_plots[id]<<-list(value)
 if(!isTRUE(getOption('knitr.in.progress'))) {
  if(inherits(value,'ggplot'))print(value)
  dev.off()
 }
 if(inherits(value,'htmlwidget')) {
  html<-file.path(res_output_dir,paste0(id,'.html'));pngfile<-sub('html$','png',html)
  htmlwidgets::saveWidget(value,html,selfcontained=FALSE)
  renderer<-getOption('results.widget.renderer')
  if(is.function(renderer))return(renderer(value,id,html))
 }
 invisible(value)
}
# Normalize only representation-specific environments, functions and timings.
# All ordinary numbers, attributes, arrays, data frames and factor levels survive.
res_normalize <- function(x) {
 if(inherits(x,'key'))return(openssl::write_pem(x))
 if(inherits(x,'igraph'))return(list(vertices=res_normalize(igraph::as_data_frame(x,what='vertices')),edges=res_normalize(igraph::as_data_frame(x,what='edges')),directed=igraph::is_directed(x),attributes=res_normalize(igraph::graph_attr(x))))
 if(is.environment(x))return('<environment>')
 if(is.function(x))return(paste(deparse(x),collapse='\n'))
 if(inherits(x,'ggplot'))return(list(data=res_normalize(x$data),layers=lapply(x$layers,function(layer)if(is.data.frame(layer$data))res_normalize(layer$data)else NULL)))
 if(inherits(x,'lm'))return(list(coefficients=coef(x),residuals=residuals(x),fitted=fitted(x),rank=x$rank,df.residual=x$df.residual,covariance=vcov(x),model=res_normalize(x$model)))
 if(is.language(x)||is.expression(x))return(paste(deparse(x),collapse='\n'))
 if(is.list(x)&&!isS4(x)) {
  old<-attributes(x)
  if(!is.null(old$graph)&&inherits(old$graph,'igraph'))old$graph<-res_normalize(old$graph)
  for(n in intersect(names(x),c('elapsed_time','elapsed.time','call','start_time','end_time','end_t')))x[[n]]<-NULL
  out<-lapply(x,res_normalize)
  for(n in setdiff(names(old),c('names','.Environment','srcref','srcfile','wholeSrcref')))attr(out,n)<-old[[n]]
  return(out)
 }
 attr(x,'.Environment')<-NULL;attr(x,'srcref')<-NULL;attr(x,'srcfile')<-NULL
 x
}
res_collect <- function(envir) {
 names<-res_result_names
 names<-names[vapply(names,exists,logical(1),envir=envir,inherits=TRUE)]
 result<-list()
 for(name in names) {
  x<-get(name,envir,inherits=TRUE)
  if(is.function(x)||inherits(x,c('ggplot','htmlwidget','knitr_kable')))next
  result[[name]]<-res_normalize(x)
 }
 result$printed_outputs<-lapply(res_outputs,function(x)res_normalize(x$value))
 result$source_table_payloads<-lapply(res_tables,function(x)res_normalize(x$data))
 result$figure_data<-lapply(res_plots,function(x)if(inherits(x,'ggplot'))res_normalize(x)else if(inherits(x,'plotly'))lapply(plotly::plotly_build(x)$x$data,function(trace)trace[intersect(names(trace),c('x','y','z','type'))])else NULL)
 result
}
res_save <- function(envir,directory) {
 dir.create(directory,recursive=TRUE,showWarnings=FALSE)
 results<-res_collect(envir)
 saveRDS(results,file.path(directory,'results.rds'),version=3)
 saveRDS(res_outputs,file.path(directory,'outputs.rds'),version=3)
 saveRDS(res_tables,file.path(directory,'tables.rds'),version=3)
 for(name in names(results)) {
  x<-results[[name]]
  if(is.data.frame(x)&&!any(vapply(x,is.list,logical(1))))write.csv(x,file.path(directory,paste0(name,'.csv')),row.names=FALSE)
 }
 for(name in names(res_tables)) {
  x<-res_tables[[name]]$data
  if(is.data.frame(x)||is.matrix(x))write.csv(x,file.path(directory,paste0(name,'.csv')),row.names=FALSE)
 }
 writeLines(capture.output(sessionInfo()),file.path(directory,'session-info.txt'))
 invisible(results)
}

# Freeze the first synthetic demonstration keys and randomized encryption bytes.
# These public demonstration keys carry no funds or production authority.
res_rsa_keygen <- function(bits=2048,...) {
 res_crypto_index<<-res_crypto_index+1L
 file<-file.path(res_input_dir,paste0('demo-key-',res_crypto_index,'.pem'))
 if(!file.exists(file)) {
  if(res_mode!='record')stop('Missing frozen demonstration key')
  openssl::write_pem(openssl::rsa_keygen(bits=bits,...),file)
 }
 openssl::read_key(file)
}
res_rsa_encrypt <- function(data,pubkey,...) {
 file<-file.path(res_input_dir,'demo-encryption.rds')
 fingerprint<-digest::digest(list(data=data,key=openssl::write_pem(pubkey)),algo='sha256')
 if(!file.exists(file)) {
  if(res_mode!='record')stop('Missing frozen encryption fixture')
  saveRDS(list(fingerprint=fingerprint,value=openssl::rsa_encrypt(data,pubkey,...)),file)
 }
 fixture<-readRDS(file);stopifnot(identical(fingerprint,fixture$fingerprint));fixture$value
}
