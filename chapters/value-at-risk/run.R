# Run from the project folder, in a fresh R session.
local({
 args<-commandArgs(trailingOnly=TRUE)
 if(length(args))Sys.setenv(RESULTS_OUTPUT_DIR=args[1])
 source("chapters/value-at-risk/setup.R",local=TRUE)
 source(file.path(res_module_dir,"analysis.R"),local=TRUE)
 res_save(environment(),res_output_dir)
 utils::write.csv(modern_risk_results$forecasts, file.path(res_output_dir, "daily-risk-audit.csv"),
                  row.names = FALSE)
 cat("Results written to",normalizePath(res_output_dir),"\n")
})
