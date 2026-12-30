# Run from the project folder, in a fresh R session.
local({
 args<-commandArgs(trailingOnly=TRUE)
 if(length(args))Sys.setenv(RESULTS_OUTPUT_DIR=args[1])
 source("chapters/blockchain/setup.R",local=TRUE)
 source(file.path(res_module_dir,"analysis.R"),local=TRUE)
 res_save(environment(),res_output_dir)

 ## ---- tbl-blockchain-concept-8 ----
 # Account for the two spent outputs in satoshis before displaying BTC.
 units <- 1e8
 inputs <- c(80000000, 40000000)
 outputs <- c(90000000, 28000000)
 fee <- sum(inputs) - sum(outputs)
 stopifnot(fee >= 0, sum(outputs) + fee == sum(inputs))
 transaction <- data.frame(
   side = c("Input", "Input", "Output", "Output", "Fee"),
   reference = c("Previous output 1", "Previous output 2", "New output 1",
                 "New output 2", "Implicit remainder"),
   amount_btc = c(inputs, outputs, fee) / units,
   controlled_by = c("Alice key", "Alice key", "Bob key", "Alice key", "Miner"),
   role = c("Spent source of value", "Spent source of value", "Payment to receiver",
            "Change back to sender", "Incentive for inclusion"))
 write.csv(transaction, file.path(res_output_dir, "utxo-payment.csv"), row.names = FALSE)
 cat("Results written to",normalizePath(res_output_dir),"\n")
})
