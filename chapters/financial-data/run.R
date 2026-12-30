# Rscript --vanilla chapters/financial-data/run.R [output-dir], from the project folder.
local({
 args<-commandArgs(trailingOnly=TRUE)
 source("chapters/financial-data/setup.R",local=TRUE)
 directory<-if(length(args))args[1] else file.path(dirname(dirname(financial_data_dir)), "output", basename(financial_data_dir))
 dir.create(directory,recursive=TRUE,showWarnings=FALSE)
 # The original base-R plotting sequence is also retained, in this results PDF.
 # This is a figure output, not a rendering of the manuscript.
 pdf(file.path(directory,"base-r-charts.pdf"),width=6,height=4)
 on.exit(dev.off(),add=TRUE)
 source("chapters/financial-data/analysis.R",local=TRUE)
 source("chapters/financial-data/output.R",local=TRUE)
 save_market_results(environment(),directory)
 cat("Financial-data results written to",normalizePath(directory),"\n")
})
