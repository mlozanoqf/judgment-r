# Expanding-sample estimation, with the original starts and safeguards.
refit_garch_daily <- function(u, test_returns, theta_full, omega_vt, alpha_vt, beta_vt) {
daily_refits <- list()

for (h in seq_len(nrow(test_returns))) {
  past <- c(u, head(test_returns$return, h - 1L))
  if (h == 1L) {
    pf <- unname(theta_full)
    pv <- c(unname(omega_vt), unname(alpha_vt), unname(beta_vt))
  } else {
    full_fit <- optim(c(4e-6, 0.2, 0.7), nll_garch, u = past,
      method = "L-BFGS-B", lower = c(1e-12, 0, 0),
      upper = c(Inf, 1 - 1e-6, 1 - 1e-6),
      control = list(parscale = c(1e-6, 0.1, 0.1), factr = 1e7, pgtol = 1e-10))
    target <- var(past)
    vt_fit <- optim(c(0.2, 0.7), nll_garch_vt, u = past,
      long_run_variance = target, method = "L-BFGS-B",
      lower = c(0, 0), upper = c(1 - 1e-6, 1 - 1e-6))
    # Retry an unsuccessful search using the previous fit and finer numerical steps.
    if (vt_fit$convergence != 0) {
      vt_fit <- optim(unname(pv[2:3]), nll_garch_vt, u = past,
        long_run_variance = target, method = "L-BFGS-B",
        lower = c(0, 0), upper = c(1 - 1e-6, 1 - 1e-6),
        control = list(parscale = c(0.1, 0.1), ndeps = c(1e-5, 1e-5), maxit = 2000))
    }
    stopifnot(full_fit$convergence == 0, vt_fit$convergence == 0)
    pf <- unname(full_fit$par)
    pv <- c(target * (1 - sum(vt_fit$par)), unname(vt_fit$par))
    stopifnot(nll_garch(pf, past) <= nll_garch(pv, past) + 1e-6)
  }
  for (model in c("Full MLE", "Variance targeting")) {
    p <- if (model == "Full MLE") pf else pv
    stopifnot(all(p >= 0), p[1] > 0, sum(p[2:3]) < 1)
    last_v <- tail(garch_variance(past, p[1], p[2], p[3]), 1)
    prediction <- p[1] + p[2] * tail(past, 1)^2 + p[3] * last_v
    daily_refits[[length(daily_refits) + 1L]] <- tibble(
      date = test_returns$date[h], model = model, forecast = prediction,
      squared_return = test_returns$squared_return[h],
      policy = "Daily re-estimation", training_n = length(past),
      omega = p[1], alpha = p[2], beta = p[3])
  }
}

daily_refits <- bind_rows(daily_refits)
  daily_refits
}
