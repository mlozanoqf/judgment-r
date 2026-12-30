# From the project folder: Rscript --vanilla chapters/introduction/run.R [output-dir]
local({
 args<-commandArgs(trailingOnly=TRUE)
 source('chapters/introduction/setup.R',local=TRUE)
 source('chapters/introduction/analysis.R',local=TRUE)
 output_dir<-if(length(args))args[1] else file.path(dirname(dirname(introduction_dir)), "output", basename(introduction_dir))
 dir.create(output_dir,recursive=TRUE,showWarnings=FALSE)
 saveRDS(list(R_packages=R_packages,reference_date=reference_date),
         file.path(output_dir,'results.rds'),version=3)
 writeLines(cran_summary,file.path(output_dir,'cran-summary.txt'))
 writeLines(capture.output(sessionInfo()),file.path(output_dir,'session-info.txt'))
 cat(cran_summary,'\n')
})
