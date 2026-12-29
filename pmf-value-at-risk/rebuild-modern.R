# Run from companion-r. The output path may be outside the repository.
# For the book use pmf-value-at-risk/data as INPUT_DIR. Use a separate output folder.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) {
  stop("Usage: Rscript --vanilla pmf-value-at-risk/rebuild-modern.R INPUT_DIR OUTPUT_DIR")
}
source("pmf-value-at-risk/market-panel.R")
source("pmf-allocation/modern.R")
source("pmf-value-at-risk/modern.R")

panel <- read_market_panel(args[1L])
allocation <- modern_allocation(panel)
risk <- modern_risk(panel, historical_risk_weights("pmf-value-at-risk/data/dataR.txt"))
dir.create(args[2L], showWarnings = FALSE, recursive = TRUE)

saveRDS(allocation[setdiff(names(allocation), "trades")],
        file.path(args[2L], "modern-allocation.rds"), version = 3)
saveRDS(risk[setdiff(names(risk), "forecasts")],
        file.path(args[2L], "modern-risk.rds"), version = 3)
utils::write.csv(allocation$trades, file.path(args[2L], "rebalance-audit.csv"), row.names = FALSE)
utils::write.csv(risk$forecasts, file.path(args[2L], "daily-risk-audit.csv"), row.names = FALSE)
