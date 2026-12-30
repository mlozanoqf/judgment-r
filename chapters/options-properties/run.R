# Run from the project folder, in a fresh R session.
local({
 args<-commandArgs(trailingOnly=TRUE)
 if(length(args))Sys.setenv(RESULTS_OUTPUT_DIR=args[1])
 source("chapters/options-properties/setup.R",local=TRUE)
 source(file.path(res_module_dir,"analysis.R"),local=TRUE)
 res_save(environment(),res_output_dir)

 ## ---- tbl-merton-claim-payoffs ----
 # One promised amount and three possible asset values at maturity.
 assets <- c(70, 100, 130)
 promise <- 100
 creditor <- pmin(assets, promise)
 shareholders <- pmax(assets - promise, 0)
 stopifnot(all(creditor + shareholders == assets))
 claims <- data.frame(assets, creditor, shareholders)
 write.csv(claims, file.path(res_output_dir, "claim-payoffs.csv"), row.names = FALSE)
 cat("Results written to",normalizePath(res_output_dir),"\n")
})
