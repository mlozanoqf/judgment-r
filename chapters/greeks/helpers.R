# Analytic European, non-dividend-paying Black-Scholes sensitivities.
# All derivatives are raw: sigma and r are decimals; theta is per year.
greeks_bs <- function(S, K, r, tau, sigma, type = "call") {
  if (length(type) != 1L || !type %in% c("call", "put"))
    stop("type must be 'call' or 'put'.")
  x <- list(S, K, r, tau, sigma)
  if (any(!vapply(x, function(z) is.numeric(z) && length(z) == 1L &&
                  is.finite(z), logical(1))) || S <= 0 || K <= 0 ||
      tau <= 0 || sigma <= 0)
    stop("Greek derivatives require finite scalars with S, K, tau and sigma positive.")
  d1 <- (log(S / K) + (r + sigma^2 / 2) * tau) / (sigma * sqrt(tau))
  d2 <- d1 - sigma * sqrt(tau)
  side <- if (type == "call") 1 else -1
  value <- if (type == "call") c.bs(S, K, r, tau, sigma) else
    p.bs(S, K, r, tau, sigma)
  vega <- S * dnorm(d1) * sqrt(tau)
  c(Value = value,
    Delta = if (type == "call") pnorm(d1) else pnorm(d1) - 1,
    Gamma = dnorm(d1) / (S * sigma * sqrt(tau)),
    Theta = -S * dnorm(d1) * sigma / (2 * sqrt(tau)) -
      side * r * K * exp(-r * tau) * pnorm(side * d2),
    Vega = vega,
    Rho = side * K * tau * exp(-r * tau) * pnorm(side * d2),
    Vanna = -dnorm(d1) * d2 / sigma,
    Volga = vega * d1 * d2 / sigma)
}

# Quantities are signed contracts; each contract pays multiplier times payoff.
greeks_portfolio <- function(positions, S, sigma, tau, r) {
  required <- c("Type", "Strike", "Quantity", "Multiplier")
  if (!all(required %in% names(positions)) || !nrow(positions) ||
      any(!positions$Type %in% c("call", "put")) ||
      any(!is.finite(positions$Quantity)) ||
      any(!is.finite(positions$Multiplier)) || any(positions$Multiplier <= 0))
    stop("Positions need valid Type, Strike, signed Quantity and positive Multiplier.")
  rows <- t(vapply(seq_len(nrow(positions)), function(j)
    greeks_bs(S, positions$Strike[j], r, tau, sigma,
              positions$Type[j]), numeric(8)))
  colSums(rows * positions$Quantity * positions$Multiplier)
}

greeks_value <- function(positions, S, sigma, tau, r) {
  if (!is.numeric(tau) || length(tau) != 1L || !is.finite(tau) || tau < 0)
    stop("Remaining maturity must be nonnegative.")
  sum(vapply(seq_len(nrow(positions)), function(j) {
    value <- if (positions$Type[j] == "call")
      c.bs(S, positions$Strike[j], r, tau, sigma) else
      p.bs(S, positions$Strike[j], r, tau, sigma)
    positions$Quantity[j] * positions$Multiplier[j] * value
  }, numeric(1)))
}

greeks_account <- function(positions, S, sigma, h, parameters,
                           rate = parameters$r, close = TRUE) {
  if (length(h) != 1L || !is.finite(h) || h < 0 || h > parameters$tau)
    stop("Elapsed years must be between zero and the common maturity.")
  initial <- greeks_value(positions, parameters$S0, parameters$sigma,
                         parameters$tau, parameters$r)
  entry <- parameters$fee * sum(abs(positions$Quantity))
  exit <- if (close) entry else 0
  cash0 <- parameters$equity - initial - entry
  cash <- cash0 * exp(parameters$r * h)
  value <- greeks_value(positions, S, sigma, parameters$tau - h, rate)
  wealth <- value + cash - exit
  c(Value = value, Entry_fee = entry, Exit_fee = exit,
    Cash0 = cash0, Cash = cash, Wealth = wealth,
    PnL = wealth - parameters$equity,
    Excess = wealth - parameters$equity * exp(parameters$r * h))
}

# First and second order Taylor terms; h advances calendar time.
greeks_taylor <- function(measures, dS = 0, dsigma = 0, h = 0, dr = 0) {
  delta <- measures[["Delta"]] * dS
  gamma <- 0.5 * measures[["Gamma"]] * dS^2
  theta <- measures[["Theta"]] * h
  vega <- measures[["Vega"]] * dsigma
  rho <- measures[["Rho"]] * dr
  vanna <- measures[["Vanna"]] * dS * dsigma
  volga <- 0.5 * measures[["Volga"]] * dsigma^2
  c(Delta = delta, Delta_gamma = delta + gamma,
    Core = delta + gamma + theta + vega + rho,
    Higher = delta + gamma + theta + vega + rho + vanna + volga,
    Gamma_term = gamma, Theta_term = theta, Vega_term = vega,
    Rho_term = rho, Vanna_term = vanna, Volga_term = volga)
}

# Display conversions only; stored raw derivatives remain available.
greeks_scaled <- function(measures, day_basis = 365) {
  c(Value = measures[["Value"]], Delta = measures[["Delta"]],
    Gamma = measures[["Gamma"]], Theta_day = measures[["Theta"]] / day_basis,
    Vega_pp = measures[["Vega"]] / 100, Rho_pp = measures[["Rho"]] / 100,
    Vanna_pp = measures[["Vanna"]] / 100,
    Volga_pp2 = measures[["Volga"]] / 10000)
}

# Shared construction for the common-expiry contracts in this case.
greeks_wings <- function(parameters, width) {
  data.frame(Type = c("call", "put"),
    Strike = parameters$K + c(width, -width),
    Quantity = parameters$contracts, Multiplier = parameters$multiplier)
}

greeks_case_measures <- function(positions, parameters, S = parameters$S0,
                                sigma = parameters$sigma, tau = parameters$tau,
                                r = parameters$r) {
  greeks_portfolio(positions, S, sigma, tau, r)
}

# This is d(rho)/dr, using decimal rates, not an extra first-order rho.
greeks_rate_curvature <- function(positions, parameters) {
  p <- parameters
  sum(vapply(seq_len(nrow(positions)), function(j) {
    K <- positions$Strike[j]
    d1 <- (log(p$S0 / K) + (p$r + p$sigma^2 / 2) * p$tau) /
      (p$sigma * sqrt(p$tau))
    d2 <- d1 - p$sigma * sqrt(p$tau)
    side <- if (positions$Type[j] == "call") 1 else -1
    curvature <- K * p$tau * exp(-p$r * p$tau) *
      (dnorm(d2) * sqrt(p$tau) / p$sigma -
         side * p$tau * pnorm(side * d2))
    positions$Quantity[j] * positions$Multiplier[j] * curvature
  }, numeric(1)))
}
