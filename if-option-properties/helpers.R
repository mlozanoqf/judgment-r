# Shared argument checks retain scalar calls and compatible vector inputs.
bs_check <- function(S, K, rf, TT, sigma) {
  inputs <- list(S = S, K = K, rf = rf, TT = TT, sigma = sigma)
  if (any(!vapply(inputs, function(x) is.numeric(x) && length(x) > 0L &&
                  all(is.finite(x)), logical(1))))
    stop("Black-Scholes inputs must be nonempty, finite numeric values.")
  sizes <- lengths(inputs)
  if (any(!sizes %in% c(1L, max(sizes))))
    stop("Input lengths must be one or the same common vector length.")
  if (any(S < 0) || any(K < 0) || any(TT < 0) || any(sigma < 0))
    stop("S, K, TT and sigma must be nonnegative; rf may be negative.")
  invisible(TRUE)
}

## ---- if-option-properties-block-01-helper ----
c.bs <- function(S, K, rf, TT, sigma) {
  bs_check(S, K, rf, TT, sigma)
  if (max(lengths(list(S, K, rf, TT, sigma))) > 1L)
    return(mapply(c.bs, S, K, rf, TT, sigma, USE.NAMES = FALSE))
  if (TT == 0) return(max(S - K, 0))
  if (K == 0) return(S)
  if (S == 0) return(0)
  if (sigma == 0) return(max(S - K * exp(-rf * TT), 0))
  d1 <- (log(S / K) + (rf + sigma^2 / 2) * TT) / (sigma * sqrt(TT))
  d2 <- d1 - sigma * sqrt(TT)
  S * pnorm(d1) - K * exp(-rf * TT) * pnorm(d2)
}

## ---- if-option-properties-block-01-helper ----
p.bs <- function(S, K, rf, TT, sigma) {
  bs_check(S, K, rf, TT, sigma)
  if (max(lengths(list(S, K, rf, TT, sigma))) > 1L)
    return(mapply(p.bs, S, K, rf, TT, sigma, USE.NAMES = FALSE))
  if (TT == 0) return(max(K - S, 0))
  if (K == 0) return(0)
  if (S == 0) return(K * exp(-rf * TT))
  if (sigma == 0) return(max(K * exp(-rf * TT) - S, 0))
  d1 <- (log(S / K) + (rf + sigma^2 / 2) * TT) / (sigma * sqrt(TT))
  d2 <- d1 - sigma * sqrt(TT)
  K * exp(-rf * TT) * pnorm(-d2) - S * pnorm(-d1)
}

# Put-term limits use half weight at a deterministic zero-payoff boundary.
bs_put_weight <- function(S, K, rf, TT) {
  strike_pv <- K * exp(-rf * TT)
  as.numeric(S < strike_pv) + 0.5 * as.numeric(S == strike_pv)
}

## ---- fig-if-option-properties-block-15-helper ----
p1.bs <- function(S, K, rf, TT, sigma) {
  bs_check(S, K, rf, TT, sigma)
  if (max(lengths(list(S, K, rf, TT, sigma))) > 1L)
    return(mapply(p1.bs, S, K, rf, TT, sigma, USE.NAMES = FALSE))
  if (K == 0) return(0)
  if (S == 0) return(K * exp(-rf * TT))
  if (TT == 0 || sigma == 0)
    return(K * exp(-rf * TT) * bs_put_weight(S, K, rf, TT))
  d1 <- (log(S / K) + (rf + sigma^2 / 2) * TT) / (sigma * sqrt(TT))
  d2 <- d1 - sigma * sqrt(TT)
  K * exp(-rf * TT) * pnorm(-d2)
}

## ---- fig-if-option-properties-block-15-helper ----
p2.bs <- function(S, K, rf, TT, sigma) {
  bs_check(S, K, rf, TT, sigma)
  if (max(lengths(list(S, K, rf, TT, sigma))) > 1L)
    return(mapply(p2.bs, S, K, rf, TT, sigma, USE.NAMES = FALSE))
  if (K == 0 || S == 0) return(0)
  if (TT == 0 || sigma == 0)
    return(S * bs_put_weight(S, K, rf, TT))
  d1 <- (log(S / K) + (rf + sigma^2 / 2) * TT) / (sigma * sqrt(TT))
  S * pnorm(-d1)
}

bin_check <- function(S0, K, sigma, TM, r, steps) {
  inputs <- list(S0 = S0, K = K, sigma = sigma, TM = TM, r = r, steps = steps)
  if (any(!vapply(inputs, function(x) is.numeric(x) && length(x) == 1L &&
                  is.finite(x), logical(1))))
    stop("bin() requires finite numeric scalars for all six inputs.")
  if (S0 < 0 || K < 0 || sigma <= 0 || TM <= 0)
    stop("bin() requires S0 >= 0, K >= 0, sigma > 0 and TM > 0. Use terminal or deterministic payoffs when TM or sigma is zero.")
  if (steps < 1 || steps != floor(steps))
    stop("steps must be a positive whole number.")
  h <- TM / steps
  if (abs(r * h) >= sigma * sqrt(h)) {
    minimum <- floor(TM * (r / sigma)^2) + 1
    suggestion <- if (is.finite(minimum))
      paste0(" Try at least ", format(minimum, scientific = FALSE), " steps.") else
      " Use a finer time grid."
    stop(paste0("CRR requires -sigma*sqrt(dt) < r*dt < sigma*sqrt(dt), so that 0 < p < 1.",
                suggestion, " Check that the rate and volatility are annual decimals and TM is in years."))
  }
  invisible(TRUE)
}

## ---- if-option-properties-block-25-helper ----
bin <- function(S0, K, sigma, TM, r, steps) {
bin_check(S0, K, sigma, TM, r, steps)
# the parameters
dt <- TM / steps
u <- exp(sigma * sqrt(dt))
d <- exp(-sigma * sqrt(dt))
a <- exp(r * dt)
p <- (a - d) / (u - d)
if (!all(is.finite(c(u, d, a, p))) || u <= d || p <= 0 || p >= 1)
  stop("The CRR weight is not numerically admissible. Increase steps or check the parameter scales.")
S <- matrix(0, steps + 1, steps)
pam <- S
peu <- S
cam <- S
ceu <- S
# the stock price process
  for(i in 1:steps) {
    j <- i + 1
    do <- seq(0, i)
    up <- rev(do)
    S[(1:j), i] <- S0 * (u ^ up) * (d ^ do) }
# the option prices at maturity.
peu[(1:(steps + 1)), steps] <- pmax(K - S[, i], 0)
pam[(1:(steps + 1)), steps] <- pmax(K - S[, i], 0)
ceu[(1:(steps + 1)), steps] <- pmax(S[, i] - K, 0)
cam[(1:(steps + 1)), steps] <- pmax(S[, i] - K, 0)
# the binomial method to price stock options.
for(j in steps:1) { # this is a reverse loop from steps to 1.
  cd <- (seq(steps:1)) # every round we compute less option prices.
  for(i in 1:cd[j]) { # option prices per step.
    peu[i, (j - 1)] <- exp(-r * dt) * (p * peu[i, j] + 
                                       (1 - p) * peu[(i + 1), j])
    ceu[i, (j - 1)] <- exp(-r * dt) * (p * ceu[i, j] + 
                                       (1 - p) * ceu[(i + 1), j])
    pam[i, (j - 1)] <- max((K - S[i, (j - 1)]), exp(-r * dt) * 
                           (p * pam[i, j] + (1 - p) * pam[(i + 1), j]))
    cam[i, (j - 1)] <- max((S[i, (j - 1)] - K), exp(-r * dt) * 
                           (p * cam[i, j] + (1 - p) * cam[(i + 1), j])) } }
# This is the final backward step in the binomial tree.
p.eu <- exp(-r * dt) * (p * peu[1, 1] + (1 - p) * peu[2, 1])
c.eu <- exp(-r * dt) * (p * ceu[1, 1] + (1 - p) * ceu[2, 1])
p.am <- max(K - S0, exp(-r * dt) * (p * pam[1, 1] + (1 - p) * pam[2, 1]))
c.am <- max(S0 - K, exp(-r * dt) * (p * cam[1, 1] + (1 - p) * cam[2, 1]))
# Results.
option <- data.frame(c.eu, p.eu, c.am, p.am)
option
}

res_helper_32_1 <- function(S0, sigma, TM, steps) {
  dt <- TM / steps
  u <- exp(sigma * dt^0.5) # Here we set u and d as a function of sigma.
  d <- exp(-sigma * dt^0.5)
  S <- matrix(0, (steps + 1), (steps + 1))
  S[1, 1] <- S0
  for(i in 2:(steps + 1)) {
    do = seq(0, i - 1)
    up = rev(do) # rev provides a reversed version of its argument. 
    S[(1:i), i] = S0 * (u ^ up) * (d ^ do) }
  S }

res_helper_33_0 <- function(S0, sigma, TM, steps) {
  dt <- TM / steps
  u <- exp(sigma * dt^0.5)
  d <- exp(-sigma * dt^0.5)
  S <- matrix(0, 2 * ((steps + 1)), (steps + 1))
  S2 <- matrix(NA, ((2 * steps) + 2), (steps + 1))
  S2[(steps + 1), 1] <- S0
  for(i in 2:(steps + 1)) {
    do = seq(0, i - 1)
    up = rev(do) # rev provides a reversed version of its argument. 
    S[(1:i), i] = S0 * (u ^ up) * (d ^ do)
    x = rep(NA, i) # These are the NA between stock prices.
    r = rev(c(seq(0, (steps - 1)), 0)) # These creates the blank spaces.
    # Here we combine NA and stock prices for each column.
    S2[(1 + r[i]):((2 * i) + r[i]), i] = as.numeric(rbind(S[(1:i), i], x))
    }
  S2 }

## ---- if-option-properties-block-43-helper ----
option.df.fun <- function(r) {
  p.real <- (exp(r*(3/12))-0.9)/(1.1-0.9)
  option_T_real <- p.real*1 + (1-p.real)*0
  option.df <- -log(option_0/option_T_real)*(12/3)
option.df
}

res_helper_52_0 <- function(u, d, n) {
  prod(sample(c(1+u, 1-d), n, replace = TRUE))
}

res_helper_68_0 <- function(u, d, n) {
  prod(sample(c(1+u, 1-d), n, replace = TRUE))
}


# Additional worked checks reuse the pricing helpers above.
hull_replica <- function(S0, up, down, payoff_up, payoff_down, rate, horizon) {
  q <- (exp(rate * horizon) - down) / (up - down)
  stopifnot(S0 > 0, up > down, q > 0, q < 1)
  delta <- (payoff_up - payoff_down) / (S0 * (up - down))
  bond <- exp(-rate * horizon) *
    (up * payoff_down - down * payoff_up) / (up - down)
  data.frame(Shares = delta, Bond = bond, Price = delta * S0 + bond,
             Q_up = q, Discounted_payoff = exp(-rate * horizon) *
               (q * payoff_up + (1 - q) * payoff_down))
}

hull_parity_trade <- function() {
  call <- c.bs(50, 50, 0.05, 1, 0.3)
  put <- p.bs(50, 50, 0.05, 1, 0.3)
  initial <- c(call + 1, -put, -50, 50 * exp(-0.05))
  data.frame(Position = c("Short call (hypothetical quote)",
                          "Buy put", "Buy one share", "Borrow PV of strike", "Net"),
    Initial = c(initial, sum(initial)),
    Below = c("0", "\\(50 - S_T\\)", "\\(S_T\\)", "-50", "0"),
    Above = c("\\(-(S_T - 50)\\)", "0", "\\(S_T\\)", "-50", "0"))
}

hull_crr_checks <- function() {
  n <- c(1, 2, 3, 4, 20, 50, 200, 500)
  h <- 1 / n
  up <- exp(0.3 * sqrt(h))
  down <- 1 / up
  q <- (exp(0.05 * h) - down) / (up - down)
  price <- vapply(n, function(k) bin(50, 50, 0.3, 1, 0.05, k)$c.eu, numeric(1))
  stopifnot(all(q > 0 & q < 1))
  data.frame(Steps = n, Q_up = q, Call = price,
             Abs_error = abs(price - c.bs(50, 50, 0.05, 1, 0.3)))
}

hull_american_nodes <- function() {
  # The existing two-step example: S0=50, K=52, T=2, sigma=.3, r=.05.
  up <- exp(0.3)
  down <- 1 / up
  q <- (exp(0.05) - down) / (up - down)
  stock <- 50 * c(up, down)
  terminal <- pmax(52 - 50 * c(up^2, up * down, down^2), 0)
  continuation <- exp(-0.05) *
    (q * terminal[1:2] + (1 - q) * terminal[2:3])
  immediate <- pmax(52 - stock, 0)
  chosen <- pmax(immediate, continuation)
  root <- max(2, exp(-0.05) * sum(c(q, 1 - q) * chosen))
  stopifnot(abs(root - bin(50, 52, 0.3, 2, 0.05, 2)$p.am) < 1e-12)
  data.frame(Node = c("Up at year 1", "Down at year 1"), Stock = stock,
             Exercise = immediate, Continue = continuation, Value = chosen)
}
