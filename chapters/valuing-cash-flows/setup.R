vf_module_dir <- local({
  paths <- vapply(sys.frames(), function(frame) {
    if (is.null(frame$ofile)) "" else as.character(frame$ofile)[1]
  }, character(1))
  dirname(normalizePath(tail(paths[nzchar(paths)], 1), mustWork = TRUE))
})
source(file.path(vf_module_dir, "figures.R"), local = TRUE)

# One-year risky bond. Equal payments can identify a value, but no state weight.
credit_weight <- function(quote, safe_discount, good, bad, tol = 1e-8) {
  stopifnot(is.finite(quote), is.finite(safe_discount), safe_discount > 0,
            is.finite(good), is.finite(bad))
  if (good == bad) {
    if (abs(quote - safe_discount * bad) > tol)
      stop("Equal payments imply a single safe price. This quote is inconsistent.")
    return(NA_real_)
  }
  prices <- safe_discount * c(bad, good)
  fuzz <- 16 * .Machine$double.eps * max(1, abs(quote), abs(prices))
  if (quote < min(prices) - fuzz || quote > max(prices) + fuzz)
    stop("The stated payments and safe discount do not support this quote.")
  # At an endpoint, dividing by the discount may put the weight just outside [0,1].
  if (quote == prices[1L]) return(0)
  if (quote == prices[2L]) return(1)
  max(0, min(1, (quote - prices[1L]) / (prices[2L] - prices[1L])))
}

# A lower bound on a deposit or recovery works in the opposite direction
# from a ceiling on a purchase. Test both neighboring quotes against the cash flows.
vf_cent_check <- function(item, limit, margin, minimum = FALSE) {
  direction <- if (minimum) -1 else 1
  units <- direction * floor(direction * limit * 100)
  gap <- function(x) {
    value <- margin(x)
    if (abs(value) <= 32 * .Machine$double.eps * max(1, abs(limit))) 0 else value
  }
  if (gap(units / 100) < 0) units <- units - direction
  if (gap((units + direction) / 100) >= 0) units <- units + direction
  amount <- units / 100
  adjacent <- (units + direction) / 100
  stopifnot(gap(amount) >= 0, gap(adjacent) < 0)
  data.frame(item, limit, amount, margin = gap(amount),
             adjacent, adjacent_margin = gap(adjacent))
}

# Revalue each year's savings and maintenance to test the quoted installation price.
vf_installation_bids <- function(limits, maintenance, share, gross, factors) {
  stopifnot(length(limits) == length(maintenance), length(limits) == length(share),
            length(gross) == length(factors))
  do.call(rbind, lapply(seq_along(limits), function(j) {
    flows <- share[j] * gross - maintenance[j]
    vf_cent_check(paste("Installation, row", j), limits[j],
                  function(price) sum(flows * factors) - price)
  }))
}
