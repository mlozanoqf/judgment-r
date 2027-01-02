# Calculation helpers use the shared support runtime.


# Local RNG use keeps all earlier examples and the caller's stream unchanged.
hull_with_seed <- function(seed, code) {
  kind <- RNGkind()
  had_seed <- exists(".Random.seed", .GlobalEnv, inherits = FALSE)
  if (had_seed) old_seed <- get(".Random.seed", .GlobalEnv)
  on.exit({
    do.call(RNGkind, as.list(kind))
    if (had_seed) assign(".Random.seed", old_seed, .GlobalEnv)
    else if (exists(".Random.seed", .GlobalEnv, inherits = FALSE))
      rm(".Random.seed", envir = .GlobalEnv)
  })
  set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion",
           sample.kind = "Rejection")
  force(code)
}

barrier_mesh_example <- function() {
  # Condition both GBM paths on the same terminal price for illustration.
  horizon <- 1
  steps <- 8L
  times <- seq(0, horizon, length.out = steps + 1L)
  fraction <- times / horizon
  spot <- strike <- 50
  terminal <- 55
  sigma <- 0.30
  barrier <- 60
  shocks <- hull_with_seed(19256L, matrix(rnorm(2L * steps), ncol = 2L))
  brownian <- rbind(0, apply(shocks * sqrt(horizon / steps), 2L, cumsum))
  bridge <- brownian - outer(fraction, brownian[nrow(brownian), ])
  prices <- spot * exp(fraction * log(terminal / spot) + sigma * bridge)
  coarse <- seq(1L, nrow(prices), by = 4L)
  coarse_max <- apply(prices[coarse, , drop = FALSE], 2L, max)
  fine_max <- apply(prices, 2L, max)
  plain_payoff <- pmax(prices[nrow(prices), ] - strike, 0)
  stopifnot(all(abs(prices[nrow(prices), ] - terminal) < 1e-12),
            all(coarse_max < barrier),
            all((fine_max >= barrier) == c(FALSE, TRUE)))
  list(prices = data.frame(time = times, coarse_date = seq_along(times) %in% coarse,
                           path1 = prices[, 1L], path2 = prices[, 2L]),
       summary = data.frame(Path = 1:2, Terminal = prices[nrow(prices), ],
                            Maximum_coarse = coarse_max, Maximum_fine = fine_max,
                            Payoff_coarse = plain_payoff * (coarse_max < barrier),
                            Payoff_fine = plain_payoff * (fine_max < barrier)))
}

hull_lognormal_check <- function() {
  # Compare direct integration with the existing c.bs() and p.bs() functions.
  S0 <- 50; K <- 50; rate <- 0.05; sigma <- 0.3; horizon <- 1
  m <- log(S0) + (rate - sigma^2 / 2) * horizon
  v <- sigma * sqrt(horizon)
  a <- (log(K) - m) / v
  stock_term <- exp(-rate * horizon) * integrate(
    function(z) exp(m + v * z) * dnorm(z), a, 12,
    rel.tol = 1e-12)$value
  strike_term <- K * exp(-rate * horizon) * pnorm(-a)
  call <- stock_term - strike_term
  put <- call + K * exp(-rate * horizon) - S0
  reference_call <- c.bs(S0, K, rate, horizon, sigma)
  reference_put <- p.bs(S0, K, rate, horizon, sigma)
  stopifnot(abs(call - reference_call) < 1e-10,
            abs(put - reference_put) < 1e-10)
  data.frame(Quantity = c("\\(d_1\\)", "\\(d_2\\)", "Discounted stock term",
                          "Discounted strike term", "Call (integral)",
                          "Call (c.bs)", "Put (parity)", "Put (p.bs)"),
             Value = c(-a + v, -a, stock_term, strike_term, call,
                       reference_call, put, reference_put))
}

hull_gbm_path_pair <- function(increments, S0, mu, sigma, h) {
  euler <- exact <- rep(S0, nrow(increments))
  N <- ncol(increments)
  path <- data.frame(Time = (0:N) * h, Euler = S0, Exact = S0)
  for (j in seq_len(N)) {
    dw <- increments[, j]
    euler <- euler * (1 + mu * h + sigma * dw)
    exact <- exact * exp((mu - sigma^2 / 2) * h + sigma * dw)
    path$Euler[j + 1L] <- euler[1]
    path$Exact[j + 1L] <- exact[1]
  }
  list(euler = euler, exact = exact, first_path = path)
}

hull_paired_gbm <- function(M = 20000L, finest = 360L, seed = 20261108L,
                            S0 = 40, mu = 0.16, sigma = 0.2, horizon = 0.5,
                            grids = c(12L, 60L, 180L, 360L)) {
  hull_with_seed(seed, {
    stopifnot(M >= 2, M == floor(M), S0 > 0, sigma >= 0, horizon > 0,
              all(grids >= 1), all(grids == floor(grids)), all(finest %% grids == 0L))
    # Rows are independent paths; columns are consecutive fine intervals.
    dw <- matrix(rnorm(M * finest), M, finest) * sqrt(horizon / finest)
    terminal <- list()
    summaries <- list()
    biases <- list()
    sample_path <- list()
    exact_terminal <- S0 * exp((mu - sigma^2 / 2) * horizon +
                                sigma * rowSums(dw))
    for (N in grids) {
      h <- horizon / N
      stride <- finest / N
      increments <- vapply(seq_len(N), function(j) {
        cols <- ((j - 1L) * stride + 1L):(j * stride)
        rowSums(dw[, cols, drop = FALSE])
      }, numeric(M))
      pair <- hull_gbm_path_pair(increments, S0, mu, sigma, h)
      euler <- pair$euler
      exact <- pair$exact
      stopifnot(max(abs(exact - exact_terminal)) < 1e-9, all(exact > 0))
      terminal[[as.character(N)]] <- euler
      summaries[[as.character(N)]] <- data.frame(Method = paste("Euler", N),
        Mean = mean(euler), SD = sd(euler), Q025 = unname(quantile(euler, .025)),
        Q975 = unname(quantile(euler, .975)))
      difference <- euler - exact_terminal
      biases[[as.character(N)]] <- data.frame(Steps = N,
        Analytic_bias = S0 * (1 + mu * h)^N - S0 * exp(mu * horizon),
        Paired_difference = mean(difference), Paired_SE = sd(difference) / sqrt(M))
      sample_path[[as.character(N)]] <- pair$first_path
    }
    summary <- rbind(data.frame(Method = "Exact (all grids)",
      Mean = mean(exact_terminal), SD = sd(exact_terminal),
      Q025 = unname(quantile(exact_terminal, .025)),
      Q975 = unname(quantile(exact_terminal, .975))), do.call(rbind, summaries))
    rownames(summary) <- NULL
    bias <- do.call(rbind, biases)
    rownames(bias) <- NULL
    sizes <- sort(unique(pmin(c(1000L, 5000L, M), M)))
    precision <- do.call(rbind, lapply(sizes, function(k) {
      x <- exact_terminal[seq_len(k)]
      data.frame(Paths = k, Mean = mean(x), Path_SD = sd(x), Mean_SE = sd(x) / sqrt(k))
    }))
    theory <- c(Mean = S0 * exp(mu * horizon),
      SD = S0 * exp(mu * horizon) * sqrt(expm1(sigma^2 * horizon)),
      Q025 = S0 * exp((mu - sigma^2 / 2) * horizon + sigma * sqrt(horizon) * qnorm(.025)),
      Q975 = S0 * exp((mu - sigma^2 / 2) * horizon + sigma * sqrt(horizon) * qnorm(.975)))
    list(summary = summary, bias = bias, precision = precision,
         theory = theory, exact_terminal = exact_terminal, euler_terminal = terminal,
         sample_path = sample_path, paths = M, seed = seed, finest = finest,
         parameters = list(S0 = S0, mu = mu, sigma = sigma, horizon = horizon, grids = grids))
  })
}

hull_coverage_check <- function(terminal, lower, upper) {
  n <- length(terminal)
  p <- mean(terminal >= lower & terminal <= upper)
  z <- qnorm(.975)
  center <- (p + z^2 / (2 * n)) / (1 + z^2 / n)
  half <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / (1 + z^2 / n)
  data.frame(Count = sum(terminal >= lower & terminal <= upper), Paths = n,
    Proportion = p, SE_at_095 = sqrt(.95 * .05 / n),
    Wilson_low = center - half, Wilson_high = center + half)
}

hull_option_mc <- function(M = 100000L, seed = 20261109L) {
  hull_with_seed(seed, {
    S0 <- 50; K <- 50; rate <- .05; sigma <- .3; horizon <- 1
    z <- rnorm(M)
    terminal <- S0 * exp((rate - sigma^2 / 2) * horizon + sigma * sqrt(horizon) * z)
    call <- exp(-rate * horizon) * pmax(terminal - K, 0)
    put <- exp(-rate * horizon) * pmax(K - terminal, 0)
    summarize <- function(x, reference, name) {
      se <- sd(x) / sqrt(M)
      data.frame(Option = name, MC_price = mean(x), SE = se,
                 BSM = reference, Error_SE = (mean(x) - reference) / se)
    }
    list(table = rbind(summarize(call, c.bs(S0, K, rate, horizon, sigma), "Call"),
                       summarize(put, p.bs(S0, K, rate, horizon, sigma), "Put")),
      seed = seed, paths = M, terminal_mean = mean(terminal),
      terminal = terminal, discounted_call = call, discounted_put = put)
  })
}

# The left endpoint stays at its initial value. Supply the right endpoint
# at the end of each step. Update the entire interior from the previous row.
heat_profile <- function(u, spacing, diffusivity, dt, right) {
  last <- length(u)
  j <- 2:(last - 1L)
  w <- diffusivity * dt / spacing^2
  stopifnot(last >= 3L, w >= 0, w <= 0.5)
  for (boundary in right) {
    u[j] <- w * u[j - 1L] + (1 - 2*w) * u[j] + w * u[j + 1L]
    u[last] <- boundary
  }
  u
}

# The strike sits at y = 0. The numerical solution uses no option formula.
heat_call <- function(spot, strike, rate, sigma, years, dy, limit = 2) {
  stopifnot(all(spot > 0), strike > 0, sigma > 0, years > 0, dy > 0, limit > dy)
  D <- sigma^2 / 2
  half <- ceiling(limit / dy)
  y <- (-half):half * dy
  steps <- max(1, round(4 * D * years / dy^2))
  dt <- years / steps
  initial <- strike * pmax(expm1(y), 0)
  right <- strike * expm1(max(y) + D * dt * seq_len(steps))
  u <- heat_profile(initial, dy, D, dt, right)
  at <- log(spot / strike) + (rate - D) * years
  stopifnot(all(abs(at) < max(y)))
  value <- approx(y, u, xout = at)$y
  data.frame(steps, at, value, price = exp(-rate * years) * value)
}

# A scaled physical model. Only the terminal payoff is used to heat the rod.
# The two ends stay at their starting temperatures throughout the experiment.
call_rod <- function(years, sigma = 0.30, rate = 0.05, spot = 50, strike = 50,
                     dz = 0.025, half_length = 20) {
  stopifnot(years >= 0, sigma > 0, spot > 0, strike > 0, dz > 0, half_length > dz)
  cm_per_log_unit <- 10
  dollars_per_degree <- 5
  baseline <- 20
  alpha <- 0.5
  half <- ceiling(half_length / dz)
  z <- (-half):half * dz
  y <- z / cm_per_log_unit
  initial <- baseline + strike * pmax(expm1(y), 0) / dollars_per_degree
  D <- sigma^2 / 2
  seconds <- cm_per_log_unit^2 * D * years / alpha
  temperature <- initial
  if (seconds > 0) {
    steps <- ceiling(4 * alpha * seconds / dz^2)
    temperature <- heat_profile(initial, dz, alpha, seconds / steps,
                                rep(tail(initial, 1), steps))
  }
  probe <- cm_per_log_unit * (log(spot / strike) + (rate - D) * years)
  stopifnot(all(abs(probe) < max(z)))
  reading <- approx(z, temperature, xout = probe)$y
  value <- dollars_per_degree * (reading - baseline)
  list(z = z, y = y, initial = initial, temperature = temperature,
       seconds = seconds, probe = probe, reading = reading,
       value = value, price = value * exp(-rate * years))
}

# Each column is a time. Track particle 1 at 100 frames per second and
# sample all the others with exact Gaussian steps between photographs.
particle_cloud <- function(diffusivity = 0.5, n = 2000L, seed = 560746L) {
  seconds <- c(1, 4, 9)
  stopifnot(diffusivity > 0, n >= 2)
  hull_with_seed(seed, {
    axis_sample <- function() {
      path <- c(0, cumsum(rnorm(900) * sqrt(2 * diffusivity / 100)))
      others <- matrix(rnorm(3 * (n - 1L)), 3L)
      others <- others * sqrt(2 * diffusivity * diff(c(0, seconds)))
      positions <- rbind(path[1 + 100 * seconds], t(apply(others, 2, cumsum)))
      list(track = path, positions = positions)
    }
    x <- axis_sample()
    y <- axis_sample()
    list(seconds = seconds, x = x$positions, y = y$positions,
         track = cbind(x = x$track, y = y$track),
         width = sqrt(2 * diffusivity * seconds))
  })
}

# The additive model keeps the weekly dollar change calibrated at $100.
# Euler uses the same ten normal draws at the price then outstanding.
weekly_comparison <- function(start = 50, base = 100, mu = 0.15, sigma = 0.30) {
  shocks <- hull_with_seed(19256, rnorm(10))
  fraction <- mu / 52 + sigma * shocks / sqrt(52)
  data.frame(week = 0:10, fixed = start + base * c(0, cumsum(fraction)),
             proportional = start * cumprod(c(1, 1 + fraction)))
}

# Dimensionless position xi and elapsed time h. In the quantum panel
# h = hbar * t / (2 * mass * initial_position_variance).
free_packet <- function(xi, h) {
  q <- 1 + 1i * h
  (2 * pi)^(-1/4) * exp(-xi^2 / (4 * q)) / sqrt(q)
}

four_profiles <- function(xi, h, sigma = 0.30) {
  stopifnot(h >= 0, sigma > 0)
  width <- sqrt(1 + h)
  heat <- 20 + 40 * exp(-xi^2 / (2 * width^2)) / width
  brownian <- dnorm(xi, sd = width)
  quantum <- Mod(free_packet(xi, h))^2
  # For the call, one horizontal unit is 0.10 in shifted log price.
  y <- 0.10 * xi
  tau <- h / 9
  sd <- sigma * sqrt(tau)
  call <- if (h == 0) 50 * pmax(expm1(y), 0) else
    50 * (exp(y + sd^2 / 2) * pnorm(y / sd + sd) - pnorm(y / sd))
  data.frame(heat, brownian, quantum, call)
}

# Densities per turn, with f = distance / circumference. For each
# direction, superpose the constant mode and one traveling wave.
ring_density <- function(f, angle) {
  waves <- function(direction) {
    phase <- direction * 2 * pi * f - angle
    Mod((1 + exp(1i * phase)) / sqrt(2))^2
  }
  data.frame(positive = waves(1), negative = waves(-1), mixture = rep(1, length(f)))
}

# Conditional call value at a future observation date, integrated
# against the Q distribution from today. A zero residual life gives payoff.
split_call <- function(elapsed, years = 1, spot = 50, strike = 50,
                       rate = 0.05, sigma = 0.30) {
  stopifnot(elapsed >= 0, elapsed <= years, years > 0, sigma > 0,
            spot > 0, strike > 0)
  date_value <- function(z) {
    s <- spot * exp((rate - sigma^2 / 2) * elapsed + sigma * sqrt(elapsed) * z)
    c.bs(s, strike, rate, years - elapsed, sigma) * dnorm(z)
  }
  # Split at the strike for the kink at expiration. Twelve standard
  # deviations cover both tails to the precision needed in this example.
  boundary <- if (elapsed == 0) 0 else
    (log(strike / spot) - (rate - sigma^2 / 2) * elapsed) / (sigma * sqrt(elapsed))
  cut <- min(11, max(-11, boundary))
  average <- integrate(date_value, -12, cut, rel.tol = 1e-11)$value +
             integrate(date_value, cut, 12, rel.tol = 1e-11)$value
  data.frame(elapsed, remaining = years - elapsed, average,
             present = exp(-rate * elapsed) * average)
}
