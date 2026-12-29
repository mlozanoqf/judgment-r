# Rscript --vanilla pmf-financial-data/run.R [output-dir], from companion-r.
local({
 args<-commandArgs(trailingOnly=TRUE)
 source("pmf-financial-data/setup.R",local=TRUE)
 directory<-if(length(args))args[1] else file.path(pmf_data_chapter_dir,"output")
 dir.create(directory,recursive=TRUE,showWarnings=FALSE)
 # The original base-R plotting sequence is also retained, in this results PDF.
 # This is a figure output, not a rendering of the manuscript.
 pdf(file.path(directory,"base-r-charts.pdf"),width=6,height=4)
 on.exit(dev.off(),add=TRUE)
 source("pmf-financial-data/analysis.R",local=TRUE)
 source("pmf-financial-data/output.R",local=TRUE)
 save_pmf_data_results(environment(),directory)
 cat("Financial-data results written to",normalizePath(directory),"\n")
})
