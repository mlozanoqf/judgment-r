# Supplementary calculations on unchanged common samples; returns are decimals.
common_beta_comparison <- function(data, factors) {
  inputs <- prepare_sdf_gmm_inputs(data, factors)
  R <- inputs$returns_matrix
  F <- inputs$factor_matrix
  X <- cbind(1, F)
  coefficients <- solve(crossprod(X), crossprod(X, R))
  alpha <- coefficients[1, ]
  B <- t(coefficients[-1, , drop = FALSE])
  y <- colMeans(R)
  mu <- colMeans(F)
  Z <- cbind(1, B)
  free <- as.numeric(solve(crossprod(Z), crossprod(Z, y)))
  zero <- as.numeric(solve(crossprod(B), crossprod(B, y)))
  residuals <- R - X %*% coefficients
  fits <- cbind(`Traded-factor means` = as.numeric(B %*% mu),
                `Free intercept` = as.numeric(Z %*% free),
                `Zero intercept` = as.numeric(B %*% zero))
  errors <- y - fits
  eta_identity <- alpha + as.numeric(B %*% (mu - free[-1])) - free[1]
  stopifnot(max(abs(eta_identity - errors[, 2])) < 1e-12,
            max(abs(colMeans(residuals))) < 1e-12,
            max(abs(alpha - errors[, 1])) < 1e-12)
  prices <- tibble(term = c("Intercept", factors),
    traded_means_percent = 100 * c(0, mu), free_percent = 100 * free,
    zero_percent = 100 * c(0, zero))
  summary <- tibble(method = colnames(fits),
    free_prices = c(0L, ncol(B) + 1L, ncol(B)),
    rmse_pp = 100 * sqrt(colMeans(errors^2)),
    max_error_pp = 100 * apply(abs(errors), 2, max),
    centered_r_squared = 1 - colSums(errors^2) / sum((y - mean(y))^2))
  selected <- tibble(symbol = inputs$assets,
    mean_percent = 100 * y, alpha_pp = 100 * alpha,
    traded_fitted_percent = 100 * fits[, 1],
    free_fitted_percent = 100 * fits[, 2],
    zero_fitted_percent = 100 * fits[, 3]) |>
    filter(symbol %in% c("SMALL LoBM", "SMALL HiBM"))
  i <- match("SMALL LoBM", inputs$assets)
  contributions <- tibble(term = c("Intercept", factors),
    traded_contribution_pp = 100 * c(0, B[i, ] * mu),
    free_contribution_pp = 100 * c(free[1], B[i, ] * free[-1]),
    zero_contribution_pp = 100 * c(0, B[i, ] * zero))
  capm <- solve(crossprod(X[, 1:2]), crossprod(X[, 1:2], R))
  corners <- tibble(symbol = inputs$assets,
    mean_percent = 100 * y, capm_beta = capm[2, ],
    capm_fitted_percent = 100 * capm[2, ] * mu[1],
    capm_alpha_pp = 100 * capm[1, ]) |>
    filter(symbol %in% c("SMALL LoBM", "SMALL HiBM"))
  list(inputs = inputs, coefficients = coefficients, B = B, alpha = alpha,
       factor_means = mu, y = y, X = X, Z = Z, free = free, zero = zero,
       residuals = residuals, fits = fits, errors = errors,
       prices = prices, summary = summary, selected = selected,
       contributions = contributions, capm_corners = corners,
       beta_ranges = tibble(factor = factors,
         minimum = apply(B, 2, min), maximum = apply(B, 2, max)))
}

joint_alpha_hac <- function(comparison) {
  X <- comparison$X
  T <- nrow(X)
  A <- crossprod(X) / T
  # First row of A^-1 times x_t maps joint OLS scores to alpha.
  alpha_multiplier <- as.numeric(X %*% solve(A)[, 1])
  influence <- comparison$residuals * alpha_multiplier
  hac <- gmm_hac_covariance(influence)
  V <- hac$covariance / T
  eigenvalues <- eigen(V, symmetric = TRUE, only.values = TRUE)$values
  stopifnot(min(eigenvalues) > 1e-10 * max(eigenvalues))
  statistic <- as.numeric(crossprod(comparison$alpha, solve(V, comparison$alpha)))
  list(covariance = V, influence = influence,
       test = tibble(statistic = statistic, df = ncol(influence),
         p_value = pchisq(statistic, ncol(influence), lower.tail = FALSE),
         months = T, hac_lags = hac$lags),
       individual = tibble(symbol = comparison$inputs$assets,
         alpha_pp = 100 * comparison$alpha,
         hac_se_pp = 100 * sqrt(diag(V))))
}

two_pass_hac_precision <- function(comparison, conventional_fit) {
  X <- comparison$X
  Z <- comparison$Z
  T <- nrow(X)
  A_inverse <- solve(crossprod(X) / T)
  inverse_ZZ <- solve(crossprod(Z))
  gamma <- comparison$free
  eta <- comparison$errors[, "Free intercept"]
  influence <- t(vapply(seq_len(T), function(t) {
    coefficient_change <- tcrossprod(A_inverse %*% X[t, ], comparison$residuals[t, ])
    beta_change <- t(coefficient_change[-1, , drop = FALSE])
    mean_change <- comparison$inputs$returns_matrix[t, ] - comparison$y
    rhs <- crossprod(Z, mean_change - beta_change %*% gamma[-1]) +
      c(0, as.numeric(crossprod(beta_change, eta)))
    as.numeric(inverse_ZZ %*% rhs)
  }, numeric(ncol(Z))))
  hac <- gmm_hac_covariance(influence)
  covariance <- hac$covariance / T
  stopifnot(max(abs(colMeans(influence))) < 1e-10,
            max(abs(100 * gamma - coef(conventional_fit))) < 1e-10)
  list(covariance = covariance, influence = influence, lags = hac$lags,
       table = tibble(term = c("Intercept", comparison$inputs$factors),
         estimate_percent = 100 * gamma,
         conventional_se_pp = sqrt(diag(vcov(conventional_fit))),
         joint_hac_se_pp = 100 * sqrt(diag(covariance))))
}

sdf_beta_bridge <- function(first_stage, b) {
  a <- first_stage$inputs
  R <- a$returns_matrix
  F <- a$factor_matrix
  mu <- colMeans(F)
  centered_F <- sweep(F, 2, mu)
  centered_R <- sweep(R, 2, colMeans(R))
  Sigma <- crossprod(centered_F) / a$months
  C <- crossprod(centered_R, centered_F) / a$months
  B <- C %*% solve(Sigma)
  mean_m <- as.numeric(1 - crossprod(mu, b))
  stopifnot(abs(mean_m) > 1e-8)
  covariance_component <- as.numeric(Sigma %*% b)
  lambda <- covariance_component / mean_m
  beta_fitted <- as.numeric(B %*% lambda)
  g <- as.numeric(a$mean_returns - a$moment_matrix %*% b)
  normalized_b <- b / mean_m
  m <- as.numeric(1 - F %*% b)
  normalized_m <- as.numeric(1 - centered_F %*% normalized_b)
  stopifnot(max(abs(g - mean_m * (a$mean_returns - beta_fitted))) < 1e-12,
            max(abs(normalized_m - m / mean_m)) < 1e-12,
            max(abs(a$moment_matrix - C - tcrossprod(a$mean_returns, mu))) < 1e-12)
  list(mean_m = mean_m, factor_means = mu, Sigma = Sigma, C = C, B = B,
       b = b, normalized_b = normalized_b, lambda = lambda,
       beta_fitted = beta_fitted, moment_errors = g,
       table = tibble(factor = a$factors, mean_percent = 100 * mu,
         sdf_b = as.numeric(b), sigma_b_percent = 100 * covariance_component,
         implied_lambda_percent = 100 * lambda))
}

correlated_error_example <- function() {
  # Hypothetical long-run moment covariance, not estimated from book portfolios.
  sigma <- 0.01
  rho <- 0.95
  S <- sigma^2 * matrix(c(1, rho, rho, 1), 2, 2)
  g <- rbind(A = c(.001, .003), B = c(.0025, .0025))
  plus <- rowSums(g) / sqrt(2)
  minus <- (g[, 1] - g[, 2]) / sqrt(2)
  Q <- rowSums((g %*% solve(S)) * g)
  spectral_Q <- plus^2 / (sigma^2 * (1 + rho)) +
    minus^2 / (sigma^2 * (1 - rho))
  stopifnot(max(abs(Q - spectral_Q)) < 1e-12)
  list(S = S, errors = g,
       table = tibble(candidate = rownames(g),
         error1_pp = 100 * g[, 1], error2_pp = 100 * g[, 2],
         rmse_pp = 100 * sqrt(rowMeans(g^2)), weighted_Q = Q))
}

momentum_increment_comparison <- function(first_stage, second_stage, data) {
  a <- first_stage$inputs
  j <- match("Mom", a$factors)
  stopifnot(!is.na(j))
  D <- a$moment_matrix
  y <- a$mean_returns
  W <- second_stage$W
  D_restricted <- D[, -j, drop = FALSE]
  restricted <- numeric(ncol(D))
  restricted[-j] <- as.numeric(solve(crossprod(D_restricted, W %*% D_restricted),
                                   crossprod(D_restricted, W %*% y)))
  unrestricted <- second_stage$b
  error_R <- as.numeric(y - D %*% restricted)
  error_U <- as.numeric(y - D %*% unrestricted)
  Q <- function(g) a$months * as.numeric(crossprod(g, W %*% g))
  delta <- Q(error_R) - Q(error_U)
  covariance_b <- solve(crossprod(D, W %*% D)) / a$months
  wald <- unrestricted[j]^2 / covariance_b[j, j]
  stopifnot(delta >= -1e-8, abs(delta - wald) < 1e-8)
  full_beta <- common_beta_comparison(data, a$factors)
  stopifnot(identical(full_beta$inputs$dates, a$dates),
            identical(full_beta$inputs$assets, a$assets))
  list(weight_matrix = W, restricted_b = restricted,
       unrestricted_b = unrestricted, difference = delta, wald = wald,
       nominal_p_value = pchisq(delta, 1, lower.tail = FALSE),
       momentum_mean = mean(a$factor_matrix[, j]),
       free_beta_momentum_price = full_beta$free[j + 1],
       table = tibble(specification = c("Momentum loading fixed at zero", "Momentum loading free"),
         b_momentum = c(0, unrestricted[j]),
         common_weight_criterion = c(Q(error_R), Q(error_U)),
         rmse_pp = 100 * c(sqrt(mean(error_R^2)), sqrt(mean(error_U^2)))))
}
