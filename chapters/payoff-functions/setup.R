res_module_dir <- local({
 paths<-vapply(sys.frames(),function(frame)if(is.null(frame$ofile))""else as.character(frame$ofile)[1],character(1))
 dirname(normalizePath(tail(paths[nzchar(paths)],1),mustWork=TRUE))
})

source(file.path(res_module_dir,"..","..", "support","results-runtime.R"),local=TRUE)
res_init("payoff-functions",res_module_dir,environment())
source(file.path(res_module_dir,"helpers.R"),local=TRUE)
res_result_names <- c("K","S0","ST.seq","Sl","ans","c_price","cl","cs","cs.pr","pl","ps")
