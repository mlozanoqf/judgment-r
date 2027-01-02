# Frozen official provider responses, verified before parsing.
load_ff_reference <- function(url, skip, source_id, manifest = asset_ff_manifest,
                              reference_dir = asset_provider_inputs$ff_directory) {
  manifest <- manifest[manifest$source == source_id, ]
  stopifnot(nrow(manifest) == 1L, identical(url, manifest$url[[1]]))
  zip_file <- file.path(asset_data_dir, reference_dir, paste0(source_id, ".zip"))
  stopifnot(identical(unname(tools::md5sum(zip_file)), manifest$zip_md5[[1]]))
  directory <- tempfile("ff-reference-")
  dir.create(directory)
  on.exit(unlink(directory, recursive = TRUE), add = TRUE)
  utils::unzip(zip_file, exdir = directory)
  csv <- list.files(directory, pattern = "\\.csv$|\\.CSV$", full.names = TRUE)[1]
  stopifnot(identical(unname(tools::md5sum(csv)), manifest$csv_md5[[1]]))
  header <- readLines(csv, n = 20, warn = FALSE)
  declared <- grep("CRSP database", header, value = TRUE, fixed = TRUE)[1]
  match <- regexpr("[0-9]{6}", declared)
  version <- regmatches(declared, match)
  stopifnot(identical(version, manifest$crsp_version[[1]]))
  metadata <- tibble(source = source_id, url = url,
    downloaded_at_utc = manifest$downloaded_at_utc[[1]], crsp_version = version,
    declared_version = declared, archive_zip = manifest$archive_zip[[1]],
    archive_csv = manifest$archive_csv[[1]], zip_md5 = manifest$zip_md5[[1]],
    csv_md5 = manifest$csv_md5[[1]], snapshot_dir = dirname(manifest$archive_csv[[1]]))
  # The first table contains the monthly observations. The same CSV can
  # continue with annual data or a second panel under a different heading.
  lines <- readLines(csv, warn = FALSE)
  heading <- which(seq_along(lines) > skip & startsWith(lines, ","))[1]
  stopifnot(is.finite(heading))
  rows <- lines[-seq_len(heading)]
  end <- which(!nzchar(trimws(rows)))[1]
  stopifnot(is.finite(end), end > 1L)
  block <- rows[seq_len(end - 1L)]
  stopifnot(all(grepl("^[0-9]{6},", block)))
  months <- readr::read_csv(I(c(lines[heading], block)),
                           name_repair = "unique_quiet",
                           show_col_types = FALSE, progress = FALSE)
  stopifnot(nrow(months) == length(block), nrow(readr::problems(months)) == 0L)
  list(data = months, metadata = metadata)
}

# Preserve the source's table data and captions without typesetting a book.
asset_capture_table <- function(x, caption = NULL, ...) {
  key <- sprintf("asset-%02d", length(asset_tables) + 1L)
  asset_tables[[key]] <<- list(data = as.data.frame(x), caption = caption, arguments = list(...))
  x
}
asset_table_result <- function(x, ...) invisible(x)


## ---- asset-helper-parse-ff-monthly ----
parse_ff_monthly <- function(raw_data) {
  names(raw_data)[1] <- "date_raw"

  date_text <- trimws(as.character(raw_data$date_raw))
  first_blank <- which(is.na(raw_data$date_raw) | date_text == "")[1]

  if (!is.na(first_blank) && first_blank > 1) {
    raw_data <- raw_data[seq_len(first_blank - 1), ]
  }

  raw_data |>
    mutate(
      date_raw = trimws(as.character(date_raw)),
      date = lubridate::ceiling_date(lubridate::ymd(paste0(date_raw, "01")), "month") -
        lubridate::days(1)
    ) |>
    select(date, everything(), -date_raw) |>
    mutate(across(-date, ~ as.numeric(.x) / 100)) |>
    rename_with(~ gsub("-", "_", .x, fixed = TRUE))
}

## ---- asset-helper-first-last-rows ----
first_last_rows <- function(data, n = 3) {
  idx <- unique(c(seq_len(min(n, nrow(data))), seq(max(nrow(data) - n + 1, 1), nrow(data))))
  data[idx, , drop = FALSE]
}

## ---- asset-helper-annualized-performance ----
annualized_performance <- function(data, cols) {
  data |>
    select(date, all_of(cols)) |>
    pivot_longer(-date, names_to = "factor", values_to = "return") |>
    filter(!is.na(return)) |>
    group_by(factor) |>
    summarise(
      months = n(),
      annualized_return = prod(1 + return)^(12 / months) - 1,
      annualized_volatility = sd(return) * sqrt(12),
      return_per_unit_risk = annualized_return / annualized_volatility,
      .groups = "drop"
    ) |>
    arrange(return_per_unit_risk)
}

## ---- asset-helper-order-series-by-final-value ----
order_series_by_final_value <- function(data, series_col, value_col = "cumulative_return") {
  final_values <- data |>
    group_by(.data[[series_col]]) |>
    summarise(final_value = dplyr::last(.data[[value_col]]), .groups = "drop") |>
    arrange(desc(final_value))

  final_order <- final_values[[series_col]]

  data[[series_col]] <- factor(data[[series_col]], levels = final_order)
  data
}

## ---- asset-helper-portfolio-labels ----
portfolio_labels <- function(symbols) {
  tibble(symbol = symbols) |>
    mutate(
      Size = case_when(
        grepl("^SMALL|^ME1", symbol) ~ "Small",
        grepl("^ME2", symbol) ~ "2",
        grepl("^ME3", symbol) ~ "3",
        grepl("^ME4", symbol) ~ "4",
        grepl("^BIG|^ME5", symbol) ~ "Big",
        TRUE ~ NA_character_
      ),
      Value = case_when(
        grepl("LoBM|BM1", symbol) ~ "Low",
        grepl("BM2", symbol) ~ "2",
        grepl("BM3", symbol) ~ "3",
        grepl("BM4", symbol) ~ "4",
        grepl("HiBM|BM5", symbol) ~ "High",
        TRUE ~ NA_character_
      ),
      Size = factor(Size, levels = c("Small", "2", "3", "4", "Big")),
      Value = factor(Value, levels = c("Low", "2", "3", "4", "High"))
    )
}

## ---- asset-helper-fit-factor-model ----
regression_bg_tests <- function(model_tbl, order = 10L) {
  tests <- map(model_tbl$model, ~ lmtest::bgtest(
    .x, order = order, type = "Chisq", fill = NA
  ))
  tibble(
    symbol = model_tbl$symbol,
    bg_statistic = map_dbl(tests, ~ unname(.x$statistic)),
    df = map_dbl(tests, ~ unname(.x$parameter)),
    bg_p_value = map_dbl(tests, ~ .x$p.value)
  )
}

fit_factor_model <- function(data, formula) {
  data |>
    group_by(symbol) |>
    nest() |>
    mutate(
      model = map(data, ~ lm(formula, data = .x)),
      tidy = map(model, broom::tidy),
      glance = map(model, broom::glance),
      augmented = map2(model, data, ~ broom::augment(.x, data = .y))
    ) |>
    ungroup()
}

## ---- asset-helper-tidy-factor-model ----
tidy_factor_model <- function(model_tbl) {
  model_tbl |>
    select(symbol, tidy) |>
    unnest(tidy)
}

## ---- asset-helper-glance-factor-model ----
glance_factor_model <- function(model_tbl) {
  model_tbl |>
    select(symbol, glance) |>
    unnest(glance)
}

## ---- asset-helper-augment-factor-model ----
augment_factor_model <- function(model_tbl) {
  model_tbl |>
    select(symbol, augmented) |>
    unnest(augmented)
}

## ---- asset-helper-expected-return-from-betas ----
expected_return_from_betas <- function(data, model_tbl, factors) {
  factor_means <- data |>
    summarise(across(all_of(factors), ~ mean(.x, na.rm = TRUE))) |>
    pivot_longer(everything(), names_to = "term", values_to = "factor_mean")

  average_returns <- data |>
    group_by(symbol) |>
    summarise(ERe = mean(Re, na.rm = TRUE), .groups = "drop")

  alpha_tbl <- tidy_factor_model(model_tbl) |>
    filter(term == "(Intercept)") |>
    transmute(symbol, alpha = estimate)

  factor_implied <- tidy_factor_model(model_tbl) |>
    filter(term != "(Intercept)") |>
    select(symbol, term, estimate) |>
    inner_join(factor_means, by = "term") |>
    group_by(symbol) |>
    summarise(factor_implied = sum(estimate * factor_mean), .groups = "drop")

  factor_implied |>
    inner_join(alpha_tbl, by = "symbol") |>
    inner_join(average_returns, by = "symbol") |>
    left_join(portfolio_label_tbl, by = "symbol") |>
    mutate(
      ERe_percent = 100 * ERe,
      factor_implied_percent = 100 * factor_implied,
      alpha_percent = 100 * alpha,
      pricing_error_percent = ERe_percent - factor_implied_percent
    )
}

## ---- asset-helper-time-series-source-fit ----
time_series_source_fit <- function(data, model_tbl, factors) {
  data |>
    group_by(symbol) |>
    summarise(
      ERe = mean(Re, na.rm = TRUE) * 100,
      `(Intercept)` = 100,
      across(all_of(factors), ~ mean(.x, na.rm = TRUE) * 100),
      .groups = "drop"
    ) |>
    pivot_longer(
      c(`(Intercept)`, all_of(factors)),
      names_to = "term",
      values_to = "Ef"
    ) |>
    inner_join(
      tidy_factor_model(model_tbl) |>
        select(symbol, term, estimate),
      by = c("symbol", "term")
    ) |>
    rename(betas = estimate) |>
    select(symbol, term, betas, ERe, Ef) |>
    group_by(symbol) |>
    mutate(pred_temp = Ef * betas, pred = sum(pred_temp)) |>
    ungroup() |>
    select(-pred_temp) |>
    left_join(portfolio_label_tbl, by = "symbol")
}

## ---- asset-helper-symmetric-inverse ----
symmetric_inverse <- function(matrix, tolerance = 1e-10) {
  matrix <- (matrix + t(matrix)) / 2
  eigen_decomp <- eigen(matrix, symmetric = TRUE)
  cutoff <- tolerance * max(abs(eigen_decomp$values))
  inverse_values <- ifelse(abs(eigen_decomp$values) > cutoff, 1 / eigen_decomp$values, 0)
  eigen_decomp$vectors %*% diag(inverse_values, nrow = length(inverse_values)) %*% t(eigen_decomp$vectors)
}

## ---- asset-helper-prepare-sdf-gmm-inputs ----
prepare_sdf_gmm_inputs <- function(data, factors) {
  returns_wide <- data |>
    select(date, symbol, Re) |>
    pivot_wider(names_from = symbol, values_from = Re) |>
    arrange(date)

  factors_wide <- data |>
    distinct(date, across(all_of(factors))) |>
    arrange(date)

  model_data <- inner_join(returns_wide, factors_wide, by = "date") |>
    filter(if_all(-date, ~ !is.na(.x)))

  asset_names <- setdiff(names(returns_wide), "date")
  returns_matrix <- model_data |>
    select(all_of(asset_names)) |>
    as.matrix()

  factor_matrix <- model_data |>
    select(all_of(factors)) |>
    as.matrix()

  moment_matrix <- crossprod(returns_matrix, factor_matrix) / nrow(returns_matrix)
  rownames(moment_matrix) <- asset_names
  colnames(moment_matrix) <- factors

  list(
    dates = model_data$date,
    assets = asset_names,
    factors = factors,
    returns_matrix = returns_matrix,
    factor_matrix = factor_matrix,
    mean_returns = colMeans(returns_matrix),
    moment_matrix = moment_matrix,
    months = nrow(returns_matrix),
    n_assets = ncol(returns_matrix),
    n_factors = length(factors)
  )
}

## ---- asset-helper-moment-series-for-b ----
moment_series_for_b <- function(inputs, b) {
  sdf_values <- as.numeric(1 - inputs$factor_matrix %*% b)
  inputs$returns_matrix * sdf_values
}

## ---- asset-helper-gmm-hac-covariance ----
gmm_hac_covariance <- function(moment_series, lags = NULL) {
  moment_series <- as.matrix(moment_series)
  months <- nrow(moment_series)
  stopifnot(months > 1L, all(is.finite(moment_series)))
  if (is.null(lags)) lags <- floor(4 * (months / 100)^(2 / 9))
  stopifnot(length(lags) == 1L, is.finite(lags), lags >= 0,
            lags == as.integer(lags), lags < months)
  centered <- sweep(moment_series, 2, colMeans(moment_series))
  covariance <- crossprod(centered) / months
  for (lag in seq_len(lags)) {
    gamma <- crossprod(centered[(lag + 1L):months, , drop = FALSE],
                       centered[seq_len(months - lag), , drop = FALSE]) / months
    covariance <- covariance + (1 - lag / (lags + 1)) * (gamma + t(gamma))
  }
  list(covariance = (covariance + t(covariance)) / 2,
       lags = as.integer(lags), method = "Newey-West (Bartlett, centered)")
}

## ---- asset-helper-fit-sdf-gmm-first-stage ----
fit_sdf_gmm_first_stage <- function(data, factors, model_label) {
  inputs <- prepare_sdf_gmm_inputs(data, factors)
  D <- inputs$moment_matrix
  mean_returns <- inputs$mean_returns
  dtd_inverse <- symmetric_inverse(crossprod(D))
  b1 <- as.numeric(dtd_inverse %*% crossprod(D, mean_returns))
  names(b1) <- factors

  fitted_returns <- as.numeric(D %*% b1)
  pricing_errors <- mean_returns - fitted_returns
  moment_series <- moment_series_for_b(inputs, b1)
  hac <- gmm_hac_covariance(moment_series)
  moment_covariance <- hac$covariance
  vcov_b1 <- dtd_inverse %*% t(D) %*% moment_covariance %*% D %*% dtd_inverse / inputs$months

  coefficient_table <- tibble(
    model = model_label,
    stage = "First-stage GMM (W = I)",
    factor = factors,
    estimate = b1,
    std_error = sqrt(diag(vcov_b1)),
    t_statistic = estimate / std_error
  )

  fit_table <- tibble(
    model = model_label,
    stage = "First-stage GMM (W = I)",
    symbol = inputs$assets,
    observed_percent = 100 * mean_returns,
    fitted_percent = 100 * fitted_returns,
    pricing_error_percent = 100 * pricing_errors
  ) |>
    left_join(portfolio_label_tbl, by = "symbol")

  summary_table <- tibble(
    model = model_label,
    stage = "First-stage GMM (W = I)",
    months = inputs$months,
    n_assets = inputs$n_assets,
    n_factors = inputs$n_factors,
    identity_criterion = inputs$months * sum(pricing_errors^2),
    rmse_percent = sqrt(mean((100 * pricing_errors)^2)),
    mae_percent = mean(abs(100 * pricing_errors)),
    max_abs_error_percent = max(abs(100 * pricing_errors))
  )

  moment_table <- as_tibble(D, rownames = "symbol") |>
    rename_with(~ paste0("moment_", .x), all_of(factors)) |>
    inner_join(
      fit_table |> select(symbol, observed_percent, fitted_percent, pricing_error_percent),
      by = "symbol"
    ) |>
    left_join(portfolio_label_tbl, by = "symbol")

  list(
    inputs = inputs,
    b = b1,
    moment_covariance = moment_covariance,
    covariance_method = hac$method,
    covariance_lags = hac$lags,
    coefficient_table = coefficient_table,
    fit_table = fit_table,
    summary_table = summary_table,
    moment_table = moment_table
  )
}

## ---- asset-helper-fit-sdf-gmm-second-stage ----
fit_sdf_gmm_second_stage <- function(first_stage_result) {
  inputs <- first_stage_result$inputs
  D <- inputs$moment_matrix
  mean_returns <- inputs$mean_returns
  # The N-K reference requires identified loadings and a full-rank HAC matrix.
  eigenvalues <- eigen(first_stage_result$moment_covariance,
                       symmetric = TRUE, only.values = TRUE)$values
  stopifnot(qr(D)$rank == inputs$n_factors,
            min(eigenvalues) > 1e-10 * max(eigenvalues))
  W <- symmetric_inverse(first_stage_result$moment_covariance)
  dwd_inverse <- symmetric_inverse(t(D) %*% W %*% D)

  b2 <- as.numeric(dwd_inverse %*% t(D) %*% W %*% mean_returns)
  names(b2) <- inputs$factors

  fitted_returns <- as.numeric(D %*% b2)
  pricing_errors <- mean_returns - fitted_returns
  vcov_b2 <- dwd_inverse / inputs$months

  coefficient_table <- tibble(
    model = first_stage_result$coefficient_table$model[1],
    stage = "Second-stage GMM (W = S^-1)",
    factor = inputs$factors,
    estimate = b2,
    std_error = sqrt(diag(vcov_b2)),
    t_statistic = estimate / std_error
  )

  fit_table <- tibble(
    model = first_stage_result$coefficient_table$model[1],
    stage = "Second-stage GMM (W = S^-1)",
    symbol = inputs$assets,
    observed_percent = 100 * mean_returns,
    fitted_percent = 100 * fitted_returns,
    pricing_error_percent = 100 * pricing_errors
  ) |>
    left_join(portfolio_label_tbl, by = "symbol")

  summary_table <- tibble(
    model = first_stage_result$coefficient_table$model[1],
    stage = "Second-stage GMM (W = S^-1)",
    months = inputs$months,
    n_assets = inputs$n_assets,
    n_factors = inputs$n_factors,
    weighted_criterion = inputs$months * as.numeric(t(pricing_errors) %*% W %*% pricing_errors),
    rmse_percent = sqrt(mean((100 * pricing_errors)^2)),
    mae_percent = mean(abs(100 * pricing_errors)),
    max_abs_error_percent = max(abs(100 * pricing_errors))
  )

  list(
    W = W,
    b = b2,
    covariance_method = first_stage_result$covariance_method,
    covariance_lags = first_stage_result$covariance_lags,
    moment_rank = sum(eigenvalues > 1e-10 * max(eigenvalues)),
    factor_rank = qr(D)$rank,
    coefficient_table = coefficient_table,
    fit_table = fit_table,
    summary_table = summary_table
  )
}

## ---- asset-helper-gmm-pricing-error-vector ----
gmm_pricing_error_vector <- function(first_stage_result, b) {
  inputs <- first_stage_result$inputs
  as.numeric(inputs$mean_returns - inputs$moment_matrix %*% b)
}

asset_betas_and_means <- function(data, fits, factors) {
  means <- data |>
    group_by(symbol) |>
    summarise(mean_excess = mean(Re), .groups = "drop")
  betas <- tidy_factor_model(fits) |>
    filter(term %in% factors) |>
    select(symbol, term, estimate) |>
    pivot_wider(names_from = term, values_from = estimate)
  inner_join(means, betas, by = "symbol")
}

asset_transfer_errors <- function(input, betas, lambda, sdf_coefficients) {
  stopifnot(setequal(input$assets, betas$symbol))
  exposures <- betas[match(input$assets, betas$symbol), input$factors]
  beta_prediction <- drop(cbind(1, as.matrix(exposures)) %*% lambda)
  mean_excess <- unname(input$mean_returns)
  errors <- lapply(sdf_coefficients, function(coef) {
    stopifnot(identical(names(coef), input$factors))
    sdf <- drop(1 - input$factor_matrix %*% coef)
    stopifnot(mean(sdf) > 0)
    100 * colMeans(input$returns_matrix * sdf) / mean(sdf)
  })
  tibble(symbol = input$assets, observed_percent = 100 * mean_excess,
    beta_fitted_percent = 100 * beta_prediction,
    beta_error_pp = 100 * (mean_excess - beta_prediction),
    sdf1_error_pp = unname(errors[[1L]]), sdf2_error_pp = unname(errors[[2L]]))
}

## ---- asset-helper-gmm-j-test-table ----
gmm_j_test_table <- function(first_stage_result, second_stage_result) {
  inputs <- first_stage_result$inputs
  W <- second_stage_result$W
  df <- inputs$n_assets - inputs$n_factors

  bind_rows(
    tibble(
      model = first_stage_result$coefficient_table$model[1],
      stage = "First-stage GMM (W = I)",
      pricing_error = list(gmm_pricing_error_vector(first_stage_result, first_stage_result$b))
    ),
    tibble(
      model = second_stage_result$coefficient_table$model[1],
      stage = "Second-stage GMM (W = S^-1)",
      pricing_error = list(gmm_pricing_error_vector(first_stage_result, second_stage_result$b))
    )
  ) |>
    mutate(
      months = inputs$months,
      n_assets = inputs$n_assets,
      n_factors = inputs$n_factors,
      df = df,
      identity_criterion = map_dbl(pricing_error, ~ inputs$months * sum(.x^2)),
      weighted_criterion = map_dbl(pricing_error, ~ inputs$months * as.numeric(t(.x) %*% W %*% .x)),
      j_statistic = if_else(stage == "Second-stage GMM (W = S^-1)",
                            weighted_criterion, NA_real_),
      p_value = pchisq(j_statistic, df = df, lower.tail = FALSE)
    ) |>
    select(-pricing_error)
}
