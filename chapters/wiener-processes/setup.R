res_module_dir <- local({
 paths<-vapply(sys.frames(),function(frame)if(is.null(frame$ofile))""else as.character(frame$ofile)[1],character(1))
 dirname(normalizePath(tail(paths[nzchar(paths)],1),mustWork=TRUE))
})
library(knitr)
library(kableExtra)
library(plotly)
library(vembedr)
source(file.path(res_module_dir,"..","..", "support","results-runtime.R"),local=TRUE)
res_init("wiener-processes",res_module_dir,environment())
source(file.path(res_module_dir,"helpers.R"),local=TRUE)
res_result_names <- c("DeltaS","N","S","S0","SP_sim","SVec","TT","Time","Time2","delta_S","delta_x","delta_x1","delta_x2","delta_xhigh","delta_xlow","delta_z","delta_z1","delta_z2","delta_zhigh","dt","e1","e2","epsilon","lower.ST","mat.delta_z","mat.z","mat.z1","mean.logST","mu","nDays","nSim","nSteps","pred","rangedown","rangetop","results","rho","sig","steps","upper.ST","variance.logST","x","x1","x2","xhigh","xlow","z","zhigh")

source(file.path(res_module_dir,"..","options-properties","helpers.R"),local=TRUE)
res_result_names <- c(res_result_names, "hull_bs_integral", "hull_paired", "hull_coverage", "hull_mc")

res_result_names <- c(res_result_names, "gbm_seed", "call_implied_volatility",
                      "barrier_mesh", "heat_prices", "heat_map", "rod_readings",
                      "split_prices", "common_vol")
source(file.path(res_module_dir, "..", "options-properties", "spx-sample.R"), local = TRUE)
