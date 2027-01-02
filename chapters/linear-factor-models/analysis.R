## ---- asset-pricing-data ----
sample_end <- as.Date("2020-12-31")
download_date <- asset_reference_date
data_archive_root <- file.path("data", "asset-pricing")

ff_urls <- list(
  ff3 = "https://mba.tuck.dartmouth.edu/pages/faculty/ken.french/ftp/F-F_Research_Data_Factors_CSV.zip",
  momentum = "https://mba.tuck.dartmouth.edu/pages/faculty/ken.french/ftp/F-F_Momentum_Factor_CSV.zip",
  ff5 = "https://mba.tuck.dartmouth.edu/pages/faculty/ken.french/ftp/F-F_Research_Data_5_Factors_2x3_CSV.zip",
  portfolios_25 = "https://mba.tuck.dartmouth.edu/pages/faculty/ken.french/ftp/25_Portfolios_5x5_CSV.zip"
)




ff3_download <- load_ff_reference(ff_urls$ff3, skip = 3, source_id = "ff3")
momentum_download <- load_ff_reference(
  ff_urls$momentum,
  skip = 13,
  source_id = "momentum"
)
ff5_download <- load_ff_reference(ff_urls$ff5, skip = 3, source_id = "ff5")
portfolios_25_download <- load_ff_reference(
  ff_urls$portfolios_25,
  skip = 15,
  source_id = "portfolios_25"
)

ff_source_manifest <- bind_rows(
  ff3_download$metadata,
  momentum_download$metadata,
  ff5_download$metadata,
  portfolios_25_download$metadata
)


ff3 <- ff3_download$data |>
  parse_ff_monthly() |>
  filter(date <= sample_end)

momentum <- momentum_download$data |>
  parse_ff_monthly() |>
  filter(date <= sample_end)

ff5 <- ff5_download$data |>
  parse_ff_monthly() |>
  filter(date <= sample_end, !is.na(RMW), !is.na(CMA))

portfolios_25 <- portfolios_25_download$data |>
  parse_ff_monthly() |>
  filter(date <= sample_end)

ff3_momentum <- ff3 |>
  inner_join(momentum, by = "date") |>
  rename(SMB3 = SMB) |>
  relocate(RF, .after = Mom)

ff5_extra <- ff5 |>
  select(date, SMB, RMW, CMA) |>
  rename(SMB5 = SMB)

all_factors <- ff3_momentum |>
  inner_join(ff5_extra, by = "date") |>
  relocate(RF, .after = CMA)

factor_windows <- bind_rows(
  ff3 |> summarise(source = "Fama-French 3 factors", start = min(date), end = max(date), months = n()),
  momentum |> summarise(source = "Momentum factor", start = min(date), end = max(date), months = n()),
  ff5 |> summarise(source = "Fama-French 5 factors", start = min(date), end = max(date), months = n()),
  portfolios_25 |> summarise(source = "25 size-value portfolios", start = min(date), end = max(date), months = n())
)

data_version_controls <- tibble(
  observation = c(
    "SMALL LoBM, January 1927",
    "SMB, January 1927",
    "HML, July 1963",
    "RMW, February 1980"
  ),
  actual_percent = c(
    100 * portfolios_25$`SMALL LoBM`[portfolios_25$date == as.Date("1927-01-31")],
    100 * ff3$SMB[ff3$date == as.Date("1927-01-31")],
    100 * ff3$HML[ff3$date == as.Date("1963-07-31")],
    100 * ff5$RMW[ff5$date == as.Date("1980-02-29")]
  ),
  crsp_202607_reference_percent = c(0.4484, -0.47, -0.84, 0.07)
) |>
  mutate(
    difference = actual_percent - crsp_202607_reference_percent,
    matches_reference = abs(difference) < 1e-10
  )

if (
  all(ff_source_manifest$crsp_version == "202607") &&
    !all(data_version_controls$matches_reference)
) {
  stop("The downloaded CRSP 202607 observations do not match the reference controls.")
}

## ---- asset-data-sample-tables ----
ff_source_manifest |>
  transmute(
    source,
    crsp_version,
    downloaded_at_utc,
    archived_csv = basename(archive_csv)
  ) |>
  asset_capture_table(
    caption = "Version and provenance of the downloaded Fama-French files.",
    col.names = c("Source", "CRSP version", "Downloaded (UTC)", "Archived CSV"),
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

data_version_controls |>
  mutate(
    actual_percent = round(actual_percent, 4),
    crsp_202607_reference_percent = round(crsp_202607_reference_percent, 4),
    difference = round(difference, 8)
  ) |>
  asset_capture_table(
    caption = "Selected monthly returns used to identify the CRSP data vintage. Differences are in percentage points.",
    col.names = c(
      "Observation",
      "Downloaded value (%)",
      "CRSP 202607 reference (%)",
      "Difference",
      "Match"
    ),
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

factor_windows |>
  mutate(across(c(start, end), as.character)) |>
  asset_capture_table(
    caption = "Sample windows of the downloaded Fama-French data files.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

first_last_rows(ff3_momentum) |>
  select(date, Mkt_RF, SMB3, HML, Mom, RF) |>
  asset_capture_table(
    caption = "First and last monthly FF3, momentum and risk-free returns (decimals).",
    digits = 6,
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

first_last_rows(ff5) |>
  asset_capture_table(
    caption = "First and last monthly FF5 and risk-free returns (decimals).",
    digits = 6,
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

first_last_rows(portfolios_25) |>
  select(date, `SMALL LoBM`, `SMALL HiBM`, `BIG LoBM`, `BIG HiBM`) |>
  asset_capture_table(
    caption = "First and last monthly raw returns of the four corner portfolios (decimals).",
    digits = 6,
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-factor-performance ----
factor_perf <- annualized_performance(ff3_momentum, c("Mkt_RF", "SMB3", "HML", "Mom"))

factor_perf |>
  mutate(across(c(annualized_return, annualized_volatility, return_per_unit_risk), ~ round(.x, 4))) |>
  asset_capture_table(
    caption = "Annualized performance of the three Fama-French factors and momentum.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- fig-ff3-cumulative ----
asset_plots[["fig-ff3-cumulative"]] <- {
ff3 |>
  select(date, Mkt_RF, SMB, HML, RF) |>
  pivot_longer(-date, names_to = "factor", values_to = "return") |>
  group_by(factor) |>
  mutate(cumulative_return = cumprod(1 + return)) |>
  ungroup() |>
  order_series_by_final_value("factor") |>
  ggplot(aes(date, cumulative_return, color = factor)) +
  geom_line(linewidth = 0.8) +
  scale_y_log10(labels = scales::number_format(accuracy = 0.1)) +
  labs(x = "Date", y = "Growth index (base 1, log scale)", color = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "right")
}
asset_plots[["fig-ff3-cumulative"]]


## ---- fig-ff3-distribution ----
asset_plots[["fig-ff3-distribution"]] <- {
ff3 |>
  select(date, Mkt_RF, SMB, HML) |>
  pivot_longer(-date, names_to = "factor", values_to = "return") |>
  ggplot(aes(return, fill = factor)) +
  geom_density(alpha = 0.45, adjust = 2.5) +
  geom_vline(xintercept = 0, linetype = 2, color = "gray30") +
  coord_cartesian(xlim = c(-0.2, 0.2)) +
  labs(x = "Monthly return", y = "Density per unit of decimal return", fill = NULL) +
  scale_x_continuous(labels = scales::percent) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
}
asset_plots[["fig-ff3-distribution"]]


## ---- fig-ff-factor-risk-return ----
asset_plots[["fig-ff-factor-risk-return"]] <- {
factor_perf |>
  ggplot(aes(annualized_volatility, annualized_return, color = return_per_unit_risk)) +
  geom_hline(yintercept = 0, color = "gray70", linewidth = 0.4) +
  geom_point(size = 3, show.legend = FALSE) +
  ggrepel::geom_text_repel(aes(label = factor), color = "black", size = 3.5, seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.3) +
  labs(
    x = "Annualized volatility",
    y = "Annualized return",
    color = "Return per unit of risk"
  ) +
  scale_x_continuous(labels = scales::percent, expand = expansion(mult = c(0.08, 0.16))) +
  scale_y_continuous(labels = scales::percent, expand = expansion(mult = c(0.08, 0.22))) +
  scale_color_viridis_c(option = "C") +
  coord_cartesian(clip = "off") +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    plot.margin = margin(10, 34, 10, 10)
  )
}
asset_plots[["fig-ff-factor-risk-return"]]


## ---- fig-ff-factor-cumulative ----
asset_plots[["fig-ff-factor-cumulative"]] <- {
ff3_momentum |>
  select(date, Mkt_RF, SMB3, HML, Mom) |>
  pivot_longer(-date, names_to = "factor", values_to = "return") |>
  group_by(factor) |>
  mutate(cumulative_return = cumprod(1 + return)) |>
  ungroup() |>
  order_series_by_final_value("factor") |>
  ggplot(aes(date, cumulative_return, color = factor)) +
  geom_line(linewidth = 0.8) +
  scale_y_log10(labels = scales::number_format(accuracy = 0.1)) +
  labs(x = "Date", y = "Growth index (base 1, log scale)", color = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "right")
}
asset_plots[["fig-ff-factor-cumulative"]]


## ---- fig-ff-factor-distribution ----
asset_plots[["fig-ff-factor-distribution"]] <- {
ff3_momentum |>
  select(date, Mkt_RF, SMB3, HML, Mom) |>
  pivot_longer(-date, names_to = "factor", values_to = "return") |>
  ggplot(aes(return, fill = factor)) +
  geom_density(alpha = 0.45, adjust = 2.5) +
  geom_vline(xintercept = 0, linetype = 2, color = "gray30") +
  coord_cartesian(xlim = c(-0.2, 0.2)) +
  labs(x = "Monthly return", y = "Density per unit of decimal return", fill = NULL) +
  scale_x_continuous(labels = scales::percent) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
}
asset_plots[["fig-ff-factor-distribution"]]


## ---- asset-ff5-performance ----
ff5_perf <- annualized_performance(ff5, c("Mkt_RF", "SMB", "HML", "RMW", "CMA"))

ff5_perf |>
  mutate(across(c(annualized_return, annualized_volatility, return_per_unit_risk), ~ round(.x, 4))) |>
  asset_capture_table(
    caption = "Annualized performance of the Fama-French five factors.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-additional-factor-performance ----
all_factor_perf <- annualized_performance(
  all_factors,
  c("Mkt_RF", "SMB3", "HML", "Mom", "SMB5", "RMW", "CMA")
)

all_factor_perf |>
  mutate(across(c(annualized_return, annualized_volatility, return_per_unit_risk), ~ round(.x, 4))) |>
  asset_capture_table(
    caption = "Annualized performance of the combined factor set.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- fig-ff5-risk-return ----
asset_plots[["fig-ff5-risk-return"]] <- {
ff5_perf |>
  ggplot(aes(annualized_volatility, annualized_return, color = return_per_unit_risk)) +
  geom_hline(yintercept = 0, color = "gray70", linewidth = 0.4) +
  geom_point(size = 3, show.legend = FALSE) +
  ggrepel::geom_text_repel(aes(label = factor), color = "black", size = 3.3, seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.3) +
  labs(
    x = "Annualized volatility",
    y = "Annualized return",
    color = "Return per unit of risk"
  ) +
  scale_x_continuous(labels = scales::percent, expand = expansion(mult = c(0.08, 0.16))) +
  scale_y_continuous(labels = scales::percent, expand = expansion(mult = c(0.08, 0.22))) +
  scale_color_viridis_c(option = "C") +
  coord_cartesian(clip = "off") +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    plot.margin = margin(10, 34, 10, 10)
  )
}
asset_plots[["fig-ff5-risk-return"]]


## ---- fig-all-factor-risk-return ----
asset_plots[["fig-all-factor-risk-return"]] <- {
all_factor_perf |>
  ggplot(aes(annualized_volatility, annualized_return, color = return_per_unit_risk)) +
  geom_hline(yintercept = 0, color = "gray70", linewidth = 0.4) +
  geom_point(size = 3, show.legend = FALSE) +
  ggrepel::geom_text_repel(aes(label = factor), color = "black", size = 3.1, seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.3) +
  labs(
    x = "Annualized volatility",
    y = "Annualized return",
    color = "Return per unit of risk"
  ) +
  scale_x_continuous(labels = scales::percent, expand = expansion(mult = c(0.08, 0.16))) +
  scale_y_continuous(labels = scales::percent, expand = expansion(mult = c(0.08, 0.22))) +
  scale_color_viridis_c(option = "C") +
  coord_cartesian(clip = "off") +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    plot.margin = margin(10, 34, 10, 10)
  )
}
asset_plots[["fig-all-factor-risk-return"]]


## ---- fig-ff5-cumulative ----
asset_plots[["fig-ff5-cumulative"]] <- {
ff5 |>
  select(date, Mkt_RF, SMB, HML, RMW, CMA) |>
  pivot_longer(-date, names_to = "factor", values_to = "return") |>
  group_by(factor) |>
  mutate(cumulative_return = cumprod(1 + return)) |>
  ungroup() |>
  order_series_by_final_value("factor") |>
  ggplot(aes(date, cumulative_return, color = factor)) +
  geom_line(linewidth = 0.8) +
  scale_y_log10(labels = scales::number_format(accuracy = 0.1)) +
  labs(x = "Date", y = "Growth index (base 1, log scale)", color = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "right")
}
asset_plots[["fig-ff5-cumulative"]]


## ---- fig-all-factor-cumulative ----
asset_plots[["fig-all-factor-cumulative"]] <- {
all_factors |>
  select(date, Mkt_RF, SMB3, HML, Mom, SMB5, RMW, CMA) |>
  pivot_longer(-date, names_to = "factor", values_to = "return") |>
  group_by(factor) |>
  mutate(cumulative_return = cumprod(1 + return)) |>
  ungroup() |>
  order_series_by_final_value("factor") |>
  ggplot(aes(date, cumulative_return, color = factor)) +
  geom_line(linewidth = 0.8) +
  scale_y_log10(labels = scales::number_format(accuracy = 0.1)) +
  labs(x = "Date", y = "Growth index (base 1, log scale)", color = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "right")
}
asset_plots[["fig-all-factor-cumulative"]]


## ---- fig-ff5-distribution ----
asset_plots[["fig-ff5-distribution"]] <- {
ff5 |>
  select(date, Mkt_RF, SMB, HML, RMW, CMA) |>
  pivot_longer(-date, names_to = "factor", values_to = "return") |>
  ggplot(aes(return, fill = factor)) +
  geom_density(alpha = 0.45, adjust = 2.5) +
  geom_vline(xintercept = 0, linetype = 2, color = "gray30") +
  coord_cartesian(xlim = c(-0.2, 0.2)) +
  labs(x = "Monthly return", y = "Density per unit of decimal return", fill = NULL) +
  scale_x_continuous(labels = scales::percent) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
}
asset_plots[["fig-ff5-distribution"]]


## ---- fig-all-factor-distribution ----
asset_plots[["fig-all-factor-distribution"]] <- {
all_factors |>
  select(date, Mkt_RF, SMB3, HML, Mom, SMB5, RMW, CMA) |>
  pivot_longer(-date, names_to = "factor", values_to = "return") |>
  ggplot(aes(return, fill = factor)) +
  geom_density(alpha = 0.45, adjust = 2.5) +
  geom_vline(xintercept = 0, linetype = 2, color = "gray30") +
  coord_cartesian(xlim = c(-0.2, 0.2)) +
  labs(x = "Monthly return", y = "Density per unit of decimal return", fill = NULL) +
  scale_x_continuous(labels = scales::percent) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
}
asset_plots[["fig-all-factor-distribution"]]


## ---- asset-and-portfolio-data ----
ticker <- "FCNTX"

fund_prices <- as_tibble(readr::read_csv(asset_fund_csv, show_col_types = FALSE))

fund_downloaded_at_utc <- asset_fund_manifest$downloaded_at_utc[1]
fund_snapshot_dir <- file.path(
  data_archive_root,
  "fcntx",
  paste0("downloaded-", format(download_date, "%Y-%m-%d"))
)

fund_snapshot_csv <- file.path(fund_snapshot_dir, "FCNTX_daily_prices.csv")

fund_source_manifest <- tibble(
  source = ticker,
  provider = "Yahoo Finance via tidyquant::tq_get",
  requested_from = as.Date("1980-01-01"),
  requested_to = sample_end,
  downloaded_at_utc = fund_downloaded_at_utc,
  first_observation = min(fund_prices$date),
  last_observation = max(fund_prices$date),
  observations = nrow(fund_prices),
  archive_csv = gsub("\\\\", "/", fund_snapshot_csv),
  csv_md5 = unname(tools::md5sum(asset_fund_csv))
)


fund_returns <- fund_prices |>
  group_by(symbol) |>
  tq_transmute(
    select = adjusted,
    mutate_fun = periodReturn,
    period = "monthly",
    col_rename = "returns"
  ) |>
  ungroup() |>
  filter(date >= as.Date("1980-02-01"), date < as.Date("2020-12-01"))
stopifnot(nrow(fund_returns) == 490L,
          min(fund_returns$date) == as.Date("1980-02-29"),
          max(fund_returns$date) == as.Date("2020-11-30"))

fund_factors <- fund_returns |>
  filter(date <= max(all_factors$date)) |>
  mutate(date = lubridate::ceiling_date(date, "month") - lubridate::days(1)) |>
  left_join(all_factors, by = "date") |>
  mutate(Re = returns - RF) |>
  select(symbol, date, returns, Re, Mkt_RF, SMB3, HML, Mom, SMB5, RMW, CMA, RF)

portfolio_long <- portfolios_25 |>
  pivot_longer(-date, names_to = "symbol", values_to = "returns")


portfolio_label_tbl <- portfolio_labels(unique(portfolio_long$symbol))
label_portfolios <- c("SMALL LoBM", "SMALL HiBM", "BIG LoBM", "BIG HiBM")

portfolio_factor_data <- portfolio_long |>
  filter(date <= max(ff3_momentum$date)) |>
  inner_join(ff3_momentum, by = "date") |>
  mutate(Re = returns - RF) |>
  select(date, symbol, returns, Re, Mkt_RF, SMB3, HML, Mom) |>
  left_join(portfolio_label_tbl, by = "symbol")

portfolio_all_factor_data <- portfolio_long |>
  filter(date <= max(all_factors$date)) |>
  inner_join(all_factors, by = "date") |>
  mutate(Re = returns - RF) |>
  select(date, symbol, returns, Re, Mkt_RF, SMB3, HML, Mom, SMB5, RMW, CMA) |>
  left_join(portfolio_label_tbl, by = "symbol")

model_sample_controls <- tibble(
  model = c("FF3", "FF3 plus momentum", "FF5"),
  start = c(
    min(portfolio_factor_data$date),
    min(portfolio_factor_data$date),
    min(portfolio_all_factor_data$date)
  ),
  end = c(
    max(portfolio_factor_data$date),
    max(portfolio_factor_data$date),
    max(portfolio_all_factor_data$date)
  ),
  months = c(
    n_distinct(portfolio_factor_data$date),
    n_distinct(portfolio_factor_data$date),
    n_distinct(portfolio_all_factor_data$date)
  ),
  portfolios = c(
    n_distinct(portfolio_factor_data$symbol),
    n_distinct(portfolio_factor_data$symbol),
    n_distinct(portfolio_all_factor_data$symbol)
  ),
  expected_start = as.Date(c("1927-01-31", "1927-01-31", "1963-07-31")),
  expected_end = sample_end,
  expected_months = c(1128, 1128, 690),
  expected_portfolios = 25
) |>
  mutate(
    matches_reference = start == expected_start &
      end == expected_end &
      months == expected_months &
      portfolios == expected_portfolios
  )

if (!all(model_sample_controls$matches_reference)) {
  stop("The model samples do not match the required windows and portfolio counts.")
}

fund_factors |>
  select(symbol, date, returns, Re, Mkt_RF, SMB3, HML, Mom) |>
  slice(c(1:3, (n() - 2):n())) |>
  asset_capture_table(
    caption = "FCNTX raw and excess returns joined to factor returns. All returns are monthly decimals.",
    digits = 6,
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

model_sample_controls |>
  select(model, start, end, months, portfolios, matches_reference) |>
  mutate(across(c(start, end), as.character)) |>
  asset_capture_table(
    caption = "Estimation samples used by the asset-pricing models.",
    col.names = c("Model", "Start", "End", "Months", "Portfolios", "Match"),
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-fcntx-data-checks ----
fund_source_manifest |>
  select(
    source,
    provider,
    downloaded_at_utc,
    first_observation,
    last_observation,
    observations
  ) |>
  mutate(across(c(first_observation, last_observation), as.character)) |>
  asset_capture_table(
    caption = "Provenance of the downloaded FCNTX price series.",
    col.names = c(
      "Source",
      "Provider",
      "Downloaded (UTC)",
      "First observation",
      "Last observation",
      "Rows"
    ),
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

first_last_rows(fund_prices) |>
  select(symbol, date, adjusted) |>
  asset_capture_table(
    caption = "First and last daily FCNTX adjusted closing prices (USD per fund share).",
    digits = 6,
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

first_last_rows(fund_returns) |>
  asset_capture_table(
    caption = "First and last FCNTX monthly raw returns (decimals).",
    digits = 6,
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

first_last_rows(fund_factors) |>
  select(symbol, date, returns, Re, Mkt_RF, SMB3, HML, Mom, SMB5, RMW, CMA, RF) |>
  asset_capture_table(
    caption = "First and last FCNTX excess returns joined to all factors.",
    digits = 6,
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

first_last_rows(portfolio_factor_data) |>
  select(date, symbol, returns, Re, Mkt_RF, SMB3, HML, Mom) |>
  asset_capture_table(
    caption = "First and last portfolio observations joined to FF3 and momentum. Raw, excess and factor returns are monthly decimals.",
    digits = 6,
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

first_last_rows(portfolio_all_factor_data) |>
  select(date, symbol, returns, Re, Mkt_RF, SMB3, HML, Mom, SMB5, RMW, CMA) |>
  asset_capture_table(
    caption = "First and last 25-portfolio excess-return rows joined to the expanded factor set.",
    digits = 6,
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-fcntx-factor-performance ----
fund_factor_returns <- fund_factors |>
  select(date, Mkt_RF, SMB3, HML, Mom, SMB5, RMW, CMA, Re) |>
  rename(FCNTX = Re)

fund_factor_perf <- annualized_performance(
  fund_factor_returns,
  c("Mkt_RF", "SMB3", "HML", "Mom", "SMB5", "RMW", "CMA", "FCNTX")
)

fund_factor_perf |>
  mutate(across(c(annualized_return, annualized_volatility, return_per_unit_risk), ~ round(.x, 4))) |>
  asset_capture_table(
    caption = "Annualized performance of FCNTX excess returns and the factors.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- fig-fcntx-factor-risk-return ----
asset_plots[["fig-fcntx-factor-risk-return"]] <- {
fund_factor_perf |>
  ggplot(aes(annualized_volatility, annualized_return, color = return_per_unit_risk)) +
  geom_hline(yintercept = 0, color = "gray70", linewidth = 0.4) +
  geom_point(size = 3, show.legend = FALSE) +
  ggrepel::geom_text_repel(aes(label = factor), color = "black", size = 3.1, seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.3) +
  labs(
    x = "Annualized volatility",
    y = "Annualized return",
    color = "Return per unit of risk"
  ) +
  scale_x_continuous(labels = scales::percent, expand = expansion(mult = c(0.08, 0.16))) +
  scale_y_continuous(labels = scales::percent, expand = expansion(mult = c(0.08, 0.22))) +
  scale_color_viridis_c(option = "C") +
  coord_cartesian(clip = "off") +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    plot.margin = margin(10, 34, 10, 10)
  )
}
asset_plots[["fig-fcntx-factor-risk-return"]]


## ---- fig-fcntx-factors-cumulative ----
asset_plots[["fig-fcntx-factors-cumulative"]] <- {
fund_factor_returns |>
  pivot_longer(-date, names_to = "series", values_to = "return") |>
  group_by(series) |>
  mutate(cumulative_return = cumprod(1 + return)) |>
  ungroup() |>
  order_series_by_final_value("series") |>
  ggplot(aes(date, cumulative_return, color = series)) +
  geom_line(linewidth = 0.8) +
  scale_y_log10(labels = scales::number_format(accuracy = 0.1)) +
  labs(x = "Date", y = "Growth index (base 1, log scale)", color = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "right")
}
asset_plots[["fig-fcntx-factors-cumulative"]]


## ---- fig-fcntx-market-cumulative ----
asset_plots[["fig-fcntx-market-cumulative"]] <- {
fund_factor_returns |>
  select(date, Mkt_RF, FCNTX) |>
  pivot_longer(-date, names_to = "series", values_to = "return") |>
  group_by(series) |>
  mutate(cumulative_return = cumprod(1 + return)) |>
  ungroup() |>
  order_series_by_final_value("series") |>
  ggplot(aes(date, cumulative_return, color = series)) +
  geom_line(linewidth = 0.8) +
  scale_y_log10(labels = scales::number_format(accuracy = 0.1)) +
  labs(x = "Date", y = "Growth index (base 1, log scale)", color = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "right")
}
asset_plots[["fig-fcntx-market-cumulative"]]


## ---- fig-fcntx-market-distribution ----
asset_plots[["fig-fcntx-market-distribution"]] <- {
fund_factor_returns |>
  select(date, Mkt_RF, FCNTX) |>
  pivot_longer(-date, names_to = "series", values_to = "return") |>
  ggplot(aes(return, fill = series)) +
  geom_density(alpha = 0.45, adjust = 2.5) +
  geom_vline(xintercept = 0, linetype = 2, color = "gray30") +
  coord_cartesian(xlim = c(-0.2, 0.2)) +
  labs(x = "Monthly excess return", y = "Density per unit of decimal return", fill = NULL) +
  scale_x_continuous(labels = scales::percent) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
}
asset_plots[["fig-fcntx-market-distribution"]]


## ---- asset-portfolio-performance ----
portfolio_perf <- portfolio_long |>
  group_by(symbol) |>
  summarise(
    months = n(),
    annualized_return = prod(1 + returns)^(12 / months) - 1,
    annualized_volatility = sd(returns) * sqrt(12),
    return_per_unit_risk = annualized_return / annualized_volatility,
    .groups = "drop"
  ) |>
  arrange(return_per_unit_risk) |>
  left_join(portfolio_label_tbl, by = "symbol")

portfolio_perf |>
  select(symbol, annualized_return, annualized_volatility, return_per_unit_risk) |>
  slice(c(1:5, (n() - 4):n())) |>
  mutate(across(where(is.numeric), ~ round(.x, 4))) |>
  asset_capture_table(
    caption = "Lowest and highest return-risk ratios among the 25 size-value portfolios.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- fig-ff25-risk-return ----
asset_plots[["fig-ff25-risk-return"]] <- {
portfolio_perf |>
  ggplot(aes(annualized_volatility, annualized_return, color = return_per_unit_risk)) +
  geom_point(aes(size = return_per_unit_risk), alpha = 0.85, show.legend = TRUE) +
  ggrepel::geom_text_repel(aes(label = symbol), size = 2.8, color = "#202B36", seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.3) +
  labs(
    x = "Annualized volatility",
    y = "Annualized return",
    color = "Return / risk (color and size)"
  ) +
  scale_x_continuous(labels = scales::percent) +
  scale_y_continuous(labels = scales::percent) +
  scale_color_viridis_c(option = "C") +
  scale_size_continuous(range = c(1.1, 3.6), guide = "none") +
  judgment_figure_theme(base_size = 11) +
  guides(color = guide_colorbar(title.position = "top", barwidth = grid::unit(2.5, "in"),
    barheight = grid::unit(0.09, "in")))
}
asset_plots[["fig-ff25-risk-return"]]


## ---- fig-kf-hilo-cumulative ----
asset_plots[["fig-kf-hilo-cumulative"]] <- {
portfolios_25 |>
  select(date, `SMALL HiBM`, `BIG HiBM`, `SMALL LoBM`, `BIG LoBM`) |>
  filter(date >= as.Date("1927-07-31"), date <= as.Date("1999-12-31")) |>
  pivot_longer(-date, names_to = "portfolio", values_to = "return") |>
  group_by(portfolio) |>
  mutate(cumulative_return = cumprod(1 + return)) |>
  ungroup() |>
  order_series_by_final_value("portfolio") |>
  ggplot(aes(date, cumulative_return, color = portfolio)) +
  geom_line(linewidth = 0.8) +
  scale_y_log10(labels = scales::number_format(accuracy = 0.1)) +
  labs(x = "Date", y = "Growth index (base 1, log scale)", color = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "right")
}
asset_plots[["fig-kf-hilo-cumulative"]]


## ---- asset-portfolio-surface-table ----
portfolio_means <- portfolio_long |>
  left_join(portfolio_label_tbl, by = "symbol") |>
  group_by(Size, Value) |>
  summarise(mean_return = mean(returns, na.rm = TRUE), .groups = "drop")

portfolio_surface_data <- portfolio_means |>
  mutate(
    ME = as.integer(Size),
    BM = as.integer(Value),
    raw_return_percent = 100 * mean_return
  ) |>
  select(ME, BM, raw_return_percent)


portfolio_surface_data |>
  mutate(
    ME = factor(
      ME,
      levels = 1:5,
      labels = c("ME1 small", "ME2", "ME3", "ME4", "ME5 big")
    ),
    BM = factor(
      BM,
      levels = 1:5,
      labels = c("BM1 low", "BM2", "BM3", "BM4", "BM5 high")
    )
  ) |>
  pivot_wider(names_from = BM, values_from = raw_return_percent) |>
  arrange(ME) |>
  mutate(across(-ME, ~ round(.x, 4))) |>
  asset_capture_table(
    caption = "Mean monthly raw returns for the size-value surface (percent).",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-surface-reference ----
asset_plots[["fig-ff25-surface-original"]] <- {
file.path(asset_chapter_dir, "reference", "ff-p25-surface.png")
}


## ---- asset-regression-functions ----


## ---- asset-fcntx-capm ----
fund_capm <- fit_factor_model(fund_factors, Re ~ Mkt_RF)
fund_capm_tidy <- tidy_factor_model(fund_capm)

fund_capm_tidy |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "CAPM time-series regression for FCNTX. The intercept and its standard error use monthly decimal returns. Beta and its standard error are dimensionless.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- fig-fcntx-capm-fit ----
asset_plots[["fig-fcntx-capm-fit"]] <- {
augment_factor_model(fund_capm) |>
  ggplot(aes(date)) +
  geom_col(aes(y = Re, fill = "Observed excess return"), alpha = 0.5) +
  geom_col(aes(y = .fitted, fill = "CAPM fitted value"), alpha = 0.5) +
  labs(x = "Date", y = "Monthly excess return", fill = NULL) +
  scale_y_continuous(labels = scales::percent) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
}
asset_plots[["fig-fcntx-capm-fit"]]


## ---- fig-fcntx-capm-observed-fitted ----
asset_plots[["fig-fcntx-capm-observed-fitted"]] <- {
fund_capm_aug <- augment_factor_model(fund_capm)

fund_capm_aug |>
  ggplot(aes(Re, .fitted)) +
  geom_point(alpha = 0.75) +
  geom_abline(slope = 1, intercept = 0, linetype = 2, color = "#D55E00", linewidth = 0.8) +
  coord_fixed() +
  labs(x = "Observed excess return", y = "Fitted excess return") +
  scale_x_continuous(labels = scales::percent) +
  scale_y_continuous(labels = scales::percent) +
  theme_minimal(base_size = 12)
}
asset_plots[["fig-fcntx-capm-observed-fitted"]]


## ---- fig-fcntx-capm-residuals-fitted ----
asset_plots[["fig-fcntx-capm-residuals-fitted"]] <- {
fund_capm_aug |>
  ggplot(aes(.fitted, .resid)) +
  geom_hline(yintercept = 0, color = "gray60", linewidth = 0.5) +
  geom_point(alpha = 0.75) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 0.8) +
  labs(x = "Fitted monthly excess return", y = "Monthly residual (pp)") +
  scale_x_continuous(labels = scales::percent) +
  scale_y_continuous(labels = scales::label_number(scale = 100)) +
  theme_minimal(base_size = 12)
}
asset_plots[["fig-fcntx-capm-residuals-fitted"]]


## ---- fig-fcntx-capm-residuals-time ----
asset_plots[["fig-fcntx-capm-residuals-time"]] <- {
fund_capm_aug |>
  ggplot(aes(date, .resid)) +
  geom_hline(yintercept = 0, color = "gray60", linewidth = 0.5) +
  geom_col(fill = "#2C7FB8", alpha = 0.75) +
  labs(x = "Date", y = "Monthly residual (pp)") +
  scale_y_continuous(labels = scales::label_number(scale = 100)) +
  theme_minimal(base_size = 12)
}
asset_plots[["fig-fcntx-capm-residuals-time"]]


## ---- fig-fcntx-capm-residual-acf ----
asset_plots[["fig-fcntx-capm-residual-acf"]] <- {
fund_residual_acf <- stats::acf(fund_capm_aug$.resid, lag.max = 24, plot = FALSE)
fund_acf_band <- 1.96 / sqrt(nrow(fund_capm_aug))

tibble(
  lag = as.numeric(fund_residual_acf$lag),
  acf = as.numeric(fund_residual_acf$acf)
) |>
  filter(lag > 0) |>
  ggplot(aes(lag, acf)) +
  geom_hline(yintercept = 0, color = "gray60", linewidth = 0.5) +
  geom_hline(
    yintercept = c(-fund_acf_band, fund_acf_band),
    color = "#D55E00",
    linetype = 2,
    linewidth = 0.7
  ) +
  geom_col(fill = "#2C7FB8", alpha = 0.75) +
  labs(x = "Lag (months)", y = "Autocorrelation") +
  theme_minimal(base_size = 12)
}
asset_plots[["fig-fcntx-capm-residual-acf"]]


## ---- asset-fcntx-residual-tests ----
fund_residual_tests <- regression_bg_tests(fund_capm, order = 10L)

fund_residual_tests |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "Breusch-Godfrey residual test for the FCNTX CAPM regression through 10 monthly lags.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-portfolio-capm ----
portfolio_capm <- fit_factor_model(portfolio_factor_data, Re ~ Mkt_RF)

tidy_factor_model(portfolio_capm) |>
  filter(term == "Mkt_RF") |>
  arrange(estimate) |>
  slice(c(1:5, (n() - 4):n())) |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "Lowest and highest CAPM market betas among the 25 portfolios.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-portfolio-capm-full-table ----
tidy_factor_model(portfolio_capm) |>
  arrange(symbol, term) |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "CAPM coefficients for all 25 size-value portfolios. Intercepts and their standard errors use monthly decimal returns. Betas and their standard errors are dimensionless.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-portfolio-capm-diagnostics ----
portfolio_capm_diagnostics <- glance_factor_model(portfolio_capm) |>
  select(symbol, r.squared, adj.r.squared, sigma, AIC, BIC) |>
  arrange(r.squared)

portfolio_capm_diagnostics |>
  slice(c(1:5, (n() - 4):n())) |>
  mutate(across(where(is.numeric), ~ round(.x, 4))) |>
  asset_capture_table(
    caption = "Lowest and highest CAPM goodness-of-fit values among the 25 portfolios. R-squared values are proportions and sigma is the residual standard deviation in monthly decimal returns.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-portfolio-capm-residual-tests ----
portfolio_residual_tests <- regression_bg_tests(portfolio_capm, order = 10L)
portfolio_residual_tests |>
  arrange(bg_p_value) |>
  slice(c(1:5, (n() - 4):n())) |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "Lowest and highest Breusch-Godfrey p-values through 10 monthly lags for the 25 CAPM residual series.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-ff3-expected-returns ----
portfolio_ff3 <- fit_factor_model(portfolio_factor_data, Re ~ Mkt_RF + SMB3 + HML)
ff3_betas <- tidy_factor_model(portfolio_ff3)



ff3_expected <- expected_return_from_betas(
  portfolio_factor_data,
  portfolio_ff3,
  c("Mkt_RF", "SMB3", "HML")
)

ff3_time_series_fit <- time_series_source_fit(
  portfolio_factor_data,
  portfolio_ff3,
  c("Mkt_RF", "SMB3", "HML")
)

portfolio_ff4 <- fit_factor_model(portfolio_factor_data, Re ~ Mkt_RF + SMB3 + HML + Mom)

ff4_time_series_fit <- time_series_source_fit(
  portfolio_factor_data,
  portfolio_ff4,
  c("Mkt_RF", "SMB3", "HML", "Mom")
)

## ---- asset-ff3-hml-residualization ----
hml_residualization <- local({
  asset <- "SMALL LoBM"
  fit <- portfolio_ff3$model[[match(asset, portfolio_ff3$symbol)]]
  design <- model.matrix(fit)
  return <- model.response(model.frame(fit))
  hml <- design[, "HML"]
  controls <- qr(design[, c("(Intercept)", "Mkt_RF", "SMB3")])
  hml_residual <- qr.resid(controls, hml)
  return_residual <- qr.resid(controls, return)
  residualized_beta <- drop(crossprod(hml_residual, return_residual) /
                              crossprod(hml_residual))
  ff3_beta <- unname(coef(fit)["HML"])
  stopifnot(abs(residualized_beta - ff3_beta) < 1e-12)
  data.frame(asset, months = nrow(design), residualized_beta, ff3_beta,
             hml_only_beta = cov(hml, return) / var(hml))
})

## ---- fig-ff-market-beta-return ----
asset_plots[["fig-ff-market-beta-return"]] <- {
ff3_betas |>
  filter(term == "Mkt_RF") |>
  rename(market_beta = estimate) |>
  select(symbol, market_beta) |>
  inner_join(ff3_expected, by = "symbol") |>
  ggplot(aes(market_beta, ERe_percent)) +
  geom_point(size = 2.2) +
  labs(x = "Market beta conditional on SMB and HML", y = "Observed average excess return (%)") +
  theme_minimal(base_size = 12)
}
asset_plots[["fig-ff-market-beta-return"]]


## ---- fig-ff-size-anomaly ----
asset_plots[["fig-ff-size-anomaly"]] <- {
ff3_betas |>
  filter(term == "Mkt_RF") |>
  rename(market_beta = estimate) |>
  select(symbol, market_beta) |>
  inner_join(ff3_expected, by = "symbol") |>
  ggplot(aes(market_beta, ERe_percent, color = Size, group = Size)) +
  geom_line(alpha = 0.9, linewidth = 1.5) +
  geom_point(size = 2) +
  ggrepel::geom_text_repel(aes(label = Size), color = "black", size = 3, show.legend = FALSE, seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.3) +
  labs(x = "Market beta conditional on SMB and HML", y = "Observed average excess return (%)", color = "Size") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
}
asset_plots[["fig-ff-size-anomaly"]]


## ---- fig-ff-value-anomaly ----
asset_plots[["fig-ff-value-anomaly"]] <- {
ff3_betas |>
  filter(term == "Mkt_RF") |>
  rename(market_beta = estimate) |>
  select(symbol, market_beta) |>
  inner_join(ff3_expected, by = "symbol") |>
  ggplot(aes(market_beta, ERe_percent, color = Value, group = Value)) +
  geom_line(alpha = 0.9, linewidth = 1.5) +
  geom_point(size = 2) +
  ggrepel::geom_text_repel(aes(label = Value), color = "black", size = 3, show.legend = FALSE, seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.3) +
  labs(x = "Market beta conditional on SMB and HML", y = "Observed average excess return (%)", color = "Value") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")
}
asset_plots[["fig-ff-value-anomaly"]]


## ---- fig-ff3-time-series-fitted-average ----
asset_plots[["fig-ff3-time-series-fitted-average"]] <- {
ff3_ts_limits <- range(
  c(ff3_time_series_fit$pred, ff3_time_series_fit$ERe),
  na.rm = TRUE
) * c(0.95, 1.05)

ff3_time_series_fit |>
  distinct(symbol, pred, ERe, .keep_all = TRUE) |>
  ggplot(aes(pred, ERe)) +
  geom_abline(
    slope = 1,
    intercept = 0,
    linetype = "longdash",
    color = "orange",
    linewidth = 1.4,
    alpha = 0.55
  ) +
  geom_point(size = 1.25, color = "#235579", alpha = 0.85) +
  ggrepel::geom_text_repel(aes(label = symbol), size = 2.8,
    seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.25,
    box.padding = 0.35, point.padding = 0.18, force = 6, force_pull = 0.15,
    max.time = Inf, max.iter = 20000) +
  coord_fixed(xlim = ff3_ts_limits, ylim = ff3_ts_limits, clip = "off") +
  labs(
    x = "Fitted average excess return (%)",
    y = "Observed average excess return (%)",
    title = "FF3 sample-mean accounting check",
    subtitle = "Re ~ Mkt_RF + SMB3 + HML",
    caption = paste(
      "Monthly data:",
      min(portfolio_factor_data$date),
      "to",
      max(portfolio_factor_data$date)
    )
  ) +
  judgment_figure_theme(base_size = 11) +
  theme(plot.title = element_text(size = 12), plot.subtitle = element_text(size = 10),
    plot.margin = margin(6, 12, 5, 6))
}
asset_plots[["fig-ff3-time-series-fitted-average"]]


## ---- fig-ff4-time-series-fitted-average ----
asset_plots[["fig-ff4-time-series-fitted-average"]] <- {
ff4_ts_limits <- range(
  c(ff4_time_series_fit$pred, ff4_time_series_fit$ERe),
  na.rm = TRUE
) * c(0.95, 1.05)

ff4_time_series_fit |>
  distinct(symbol, pred, ERe, .keep_all = TRUE) |>
  ggplot(aes(pred, ERe)) +
  geom_abline(
    slope = 1,
    intercept = 0,
    linetype = "longdash",
    color = "orange",
    linewidth = 1.4,
    alpha = 0.55
  ) +
  geom_point(size = 1.25, color = "#235579", alpha = 0.85) +
  ggrepel::geom_text_repel(aes(label = symbol), size = 2.8,
    seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.25,
    box.padding = 0.35, point.padding = 0.18, force = 6, force_pull = 0.15,
    max.time = Inf, max.iter = 20000) +
  coord_fixed(xlim = ff4_ts_limits, ylim = ff4_ts_limits, clip = "off") +
  labs(
    x = "Fitted average excess return (%)",
    y = "Observed average excess return (%)",
    title = "FF3 plus momentum: sample-mean check",
    subtitle = "Re ~ Mkt_RF + SMB3 + HML + Mom",
    caption = paste(
      "Monthly data:",
      min(portfolio_factor_data$date),
      "to",
      max(portfolio_factor_data$date)
    )
  ) +
  judgment_figure_theme(base_size = 11) +
  theme(plot.title = element_text(size = 12), plot.subtitle = element_text(size = 10),
    plot.margin = margin(6, 12, 5, 6))
}
asset_plots[["fig-ff4-time-series-fitted-average"]]


## ---- asset-model-comparison-roadmap ----
model_comparison_roadmap <- tibble(
  model = c("FF3", "FF3 plus momentum", "FF5"),
  role = c("Detailed benchmark", "Fast comparison", "Fast comparison"),
  factors = c(
    "Mkt_RF, SMB3, HML",
    "Mkt_RF, SMB3, HML, Mom",
    "Mkt_RF, SMB5, HML, RMW, CMA"
  ),
  sample_start = c(
    min(portfolio_factor_data$date),
    min(portfolio_factor_data$date),
    min(portfolio_all_factor_data$date)
  ),
  sample_end = c(
    max(portfolio_factor_data$date),
    max(portfolio_factor_data$date),
    max(portfolio_all_factor_data$date)
  ),
  months = c(
    n_distinct(portfolio_factor_data$date),
    n_distinct(portfolio_factor_data$date),
    n_distinct(portfolio_all_factor_data$date)
  )
)

model_comparison_roadmap |>
  mutate(across(c(sample_start, sample_end), as.character)) |>
  asset_capture_table(
    caption = "Roadmap for the FF3 benchmark and the comparison models.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-ff-window-specification ----
ff3_factors <- c("Mkt_RF", "SMB3", "HML")
ff_common_dates <- portfolio_all_factor_data |> distinct(date)
ff3_common <- portfolio_factor_data |> semi_join(ff_common_dates, by = "date")
ff5_common <- portfolio_all_factor_data
comparable_columns <- c("date", "symbol", "returns", "Re", "Mkt_RF", "HML")
stopifnot(nrow(ff3_common) == 25L * 690L,
  identical(ff3_common |> select(all_of(comparable_columns)),
            ff5_common |> select(all_of(comparable_columns))))

native_factors <- ff5 |> select(date, native_Mkt_RF = Mkt_RF, native_HML = HML,
  native_RF = RF)
common_market <- ff3 |> select(date, Mkt_RF, HML, RF) |>
  inner_join(native_factors, by = "date")
stopifnot(identical(common_market$date, ff_common_dates$date),
  identical(common_market$HML, common_market$native_HML),
  identical(common_market$RF, common_market$native_RF))
market_difference <- 100 * (common_market$Mkt_RF - common_market$native_Mkt_RF)
ff_market_control <- tibble(
  months_differing = sum(abs(market_difference) > 1e-10),
  max_abs_difference_pp = max(abs(market_difference)))

portfolio_ff3_common <- fit_factor_model(ff3_common, Re ~ Mkt_RF + SMB3 + HML)
portfolio_ff5_common <- fit_factor_model(ff5_common,
  Re ~ Mkt_RF + SMB5 + HML + RMW + CMA)
ff_window_models <- list("FF3, long" = portfolio_ff3,
  "FF3, common" = portfolio_ff3_common, "FF5, common" = portfolio_ff5_common)
ff_window_comparison <- purrr::imap_dfr(ff_window_models, function(model, specification) {
  tidy_factor_model(model) |>
    select(symbol, term, estimate) |>
    mutate(term = recode(term, `(Intercept)` = "alpha", SMB3 = "size", SMB5 = "size")) |>
    pivot_wider(names_from = term, values_from = estimate) |>
    transmute(specification, symbol, alpha_pp = 100 * alpha,
      market = Mkt_RF, size, value = HML)
})
ff_window_corners <- ff_window_comparison |>
  filter(symbol %in% c("SMALL LoBM", "SMALL HiBM")) |>
  arrange(match(symbol, c("SMALL LoBM", "SMALL HiBM")),
    match(specification, names(ff_window_models))) |>
  select(symbol, specification, alpha_pp, market, size, value)
stopifnot(nrow(ff_window_comparison) == 3L * 25L, nrow(ff_window_corners) == 6L)

## ---- asset-history-comparisons ----
# Same observations and windows as the plots. Index levels start from one.
factor_history <- local({
  path <- function(data, window) {
    stopifnot(!is.unsorted(data$date, strictly = TRUE))
    data |>
      pivot_longer(-date, names_to = "series", values_to = "r") |>
      group_by(series) |>
      summarise(window = window, start = first(date), end = last(date),
        months = n(), annual_growth = prod(1 + r)^(12 / n()) - 1,
        lower_quartile = quantile(r, .25), upper_quartile = quantile(r, .75),
        moves_over_10pct = sum(abs(r) > .10),
        peak_date = date[which.max(cumprod(1 + r))],
        peak = max(cumprod(1 + r)), final = prod(1 + r),
        change_since_peak = final / peak - 1, .groups = "drop")
  }
  corners <- portfolios_25 |>
    filter(date >= as.Date("1927-07-31"), date <= as.Date("1999-12-31")) |>
    select(date, `SMALL HiBM`, `SMALL LoBM`, `BIG HiBM`, `BIG LoBM`)
  bind_rows(path(ff3, "FF3"), path(ff3_momentum, "FF3 with momentum"),
            path(all_factors, "Combined"), path(fund_factor_returns, "Fund"),
            path(corners, "Four corners"))
})
factor_pairs <- local({
  pair <- function(data, a, b) {
    x <- data[[a]]
    y <- data[[b]]
    tibble(first_series = a, second_series = b, months = nrow(data),
           correlation = cor(x, y), opposite_signs = sum(x * y < 0))
  }
  bind_rows(pair(ff3_momentum, "Mkt_RF", "Mom"),
            pair(all_factors, "SMB3", "SMB5"),
            pair(all_factors, "RMW", "CMA"), pair(all_factors, "HML", "CMA"),
            pair(fund_factor_returns, "FCNTX", "Mkt_RF"))
})
factor_episodes <- local({
  compound <- function(data, from, to) {
    d <- filter(data, date >= as.Date(from), date <= as.Date(to))
    stopifnot(min(d$date) == as.Date(from), max(d$date) == as.Date(to))
    d |> summarise(start = min(date), end = max(date), months = n(),
      across(all_of(setdiff(names(d), "date")), ~ prod(1 + .x) - 1))
  }
  bind_rows(compound(all_factors, "2000-02-29", "2000-03-31"),
            compound(all_factors, "2008-12-31", "2009-09-30"))
})
# ME2 BM4 less ME5 BM3, monthly percentage points at the traded factor means.
similar_market_betas <- local({
  means <- c(1, colMeans(ff3_momentum[, ff3_factors]))
  names(means) <- c("(Intercept)", ff3_factors)
  contribution <- function(asset) {
    slopes <- coef(portfolio_ff3$model[[match(asset, portfolio_ff3$symbol)]])
    100 * slopes[names(means)] * means
  }
  symbols <- c("ME2 BM4", "ME5 BM3")
  gap <- contribution(symbols[1]) - contribution(symbols[2])
  observed <- ff3_expected$ERe_percent[match(symbols, ff3_expected$symbol)]
  stopifnot(abs(sum(gap) - (observed[1] - observed[2])) < 1e-10)
  tibble(term = names(means), contribution_pp = as.numeric(gap))
})


## ---- asset-cross-sectional-beta-method ----
beta_wide <- ff3_betas |>
  select(symbol, term, estimate) |>
  pivot_wider(names_from = term, values_from = estimate) |>
  select(symbol, Mkt_RF, SMB3, HML) |>
  rename(
    beta_market = Mkt_RF,
    beta_size = SMB3,
    beta_value = HML
  )

cross_section_data <- ff3_expected |>
  select(symbol, ERe_percent) |>
  inner_join(beta_wide, by = "symbol")

cross_section_fit <- lm(ERe_percent ~ beta_market + beta_size + beta_value, data = cross_section_data)

cross_section_data |>
  arrange(symbol) |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "Beta-method cross-sectional data. Mean excess returns are monthly percentages and betas are coefficients.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

broom::tidy(cross_section_fit) |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "Cross-sectional regression on estimated betas. The intercept and prices of risk use monthly percentage returns. Standard errors are monthly percentage points.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

broom::glance(cross_section_fit) |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "Beta-method cross-sectional fit. Residual sigma uses monthly percentage points, deviance uses their square and R-squared values are proportions.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- fig-cross-sectional-beta-fit ----
asset_plots[["fig-cross-sectional-beta-fit"]] <- {
cross_section_aug <- broom::augment(cross_section_fit, data = cross_section_data)

cross_section_aug |>
  left_join(portfolio_label_tbl, by = "symbol") |>
  ggplot(aes(.fitted, ERe_percent)) +
  geom_abline(slope = 1, intercept = 0, linetype = 2, color = "#D55E00", linewidth = 0.8) +
  geom_point(size = 1.25, color = "#235579", alpha = 0.85) +
  ggrepel::geom_text_repel(aes(label = symbol), size = 2.8,
    seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.25,
    box.padding = 0.35, point.padding = 0.18,
    max.time = Inf, max.iter = 20000) +
  coord_fixed(xlim = c(0.5, 1.4), ylim = c(0.5, 1.4), clip = "off") +
  labs(
    x = "Cross-sectional fitted return (%)",
    y = "Observed average excess return (%)"
  ) +
  judgment_figure_theme(base_size = 11)
}
asset_plots[["fig-cross-sectional-beta-fit"]]


## ---- asset-cross-sectional-fitted-table ----
cross_section_aug |>
  select(symbol, ERe_percent, fitted_return_percent = .fitted) |>
  arrange(symbol) |>
  mutate(across(where(is.numeric), ~ round(.x, 4))) |>
  asset_capture_table(
    caption = "Observed and fitted average monthly excess returns from the beta method (percent).",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-sdf-gmm-ff3-first-stage ----
sdf_ff3_first_stage <- fit_sdf_gmm_first_stage(
  portfolio_factor_data,
  c("Mkt_RF", "SMB3", "HML"),
  "FF3"
)

sdf_data <- sdf_ff3_first_stage$moment_table

sdf_aug <- sdf_ff3_first_stage$fit_table |>
  transmute(
    symbol,
    ERe_percent = observed_percent,
    .fitted = fitted_percent,
    .resid = pricing_error_percent
  )

sdf_data |>
  arrange(symbol) |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "FF3 first-stage GMM data using monthly returns. The table separates observed means, uncentered moments, Db components and moment errors.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

sdf_ff3_first_stage$coefficient_table |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "FF3 first-stage SDF loadings and standard errors with identity weighting. Factor inputs are monthly decimal returns.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

sdf_ff3_first_stage$summary_table |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "FF3 first-stage moment errors in monthly percentage points. The identity criterion is the sum of squared decimal moment errors times the sample size.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-sdf-gmm-ff3-second-stage ----
sdf_ff3_second_stage <- fit_sdf_gmm_second_stage(sdf_ff3_first_stage)

sdf_ff3_second_stage$coefficient_table |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "FF3 second-stage SDF loadings and standard errors with covariance weighting. Factor inputs are monthly decimal returns.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

sdf_ff3_second_stage$summary_table |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "FF3 second-stage moment errors in monthly percentage points. The HAC criterion is a dimensionless weighted quadratic.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-sdf-gmm-j-test ----
sdf_ff3_j_tests <- gmm_j_test_table(sdf_ff3_first_stage, sdf_ff3_second_stage)

sdf_ff3_j_tests |>
  mutate(across(where(is.numeric), ~ round(.x, 6)),
         p_value = sdf_ff3_j_tests$p_value) |>
  asset_capture_table(
    caption = "FF3 SDF-GMM overidentifying-restrictions tests. The identity criterion uses squared decimal moment errors. The HAC criterion and J are dimensionless.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- fig-sdf-fit ----
asset_plots[["fig-sdf-fit"]] <- {
sdf_aug |>
  left_join(portfolio_label_tbl, by = "symbol") |>
  ggplot(aes(.fitted, ERe_percent)) +
  geom_abline(slope = 1, intercept = 0, linetype = 2, color = "#D55E00", linewidth = 0.8) +
  geom_point(size = 1.25, color = "#235579", alpha = 0.85) +
  ggrepel::geom_text_repel(aes(label = symbol), size = 2.8,
    seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.25,
    box.padding = 0.35, point.padding = 0.18,
    max.time = Inf, max.iter = 20000) +
  coord_fixed(xlim = c(0.5, 1.4), ylim = c(0.5, 1.4), clip = "off") +
  labs(
    x = "SDF moment component D b (%)",
    y = "Observed average excess return (%)"
  ) +
  judgment_figure_theme(base_size = 11)
}
asset_plots[["fig-sdf-fit"]]


## ---- asset-sdf-fitted-table ----
sdf_aug |>
  select(symbol, ERe_percent, fitted_return_percent = .fitted) |>
  arrange(symbol) |>
  mutate(across(where(is.numeric), ~ round(.x, 4))) |>
  asset_capture_table(
    caption = "Monthly observed mean excess returns and Db moment components in percentage units from first-stage SDF-GMM.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-sdf-gmm-comparison-models ----
sdf_ff4_first_stage <- fit_sdf_gmm_first_stage(
  portfolio_factor_data,
  c("Mkt_RF", "SMB3", "HML", "Mom"),
  "FF3 plus momentum"
)
sdf_ff4_second_stage <- fit_sdf_gmm_second_stage(sdf_ff4_first_stage)
sdf_ff4_j_tests <- gmm_j_test_table(sdf_ff4_first_stage, sdf_ff4_second_stage)
sdf_ff4_discount_factors <- 1 - drop(
  sdf_ff4_first_stage$inputs$factor_matrix %*% sdf_ff4_second_stage$b
)

portfolio_ff5_factor_data <- portfolio_long |>
  inner_join(ff5 |> rename(SMB5 = SMB), by = "date") |>
  mutate(Re = returns - RF) |>
  left_join(portfolio_label_tbl, by = "symbol")
stopifnot(n_distinct(portfolio_ff5_factor_data$date) == 690L,
          n_distinct(portfolio_ff5_factor_data$symbol) == 25L)
sdf_ff5_first_stage <- fit_sdf_gmm_first_stage(
  portfolio_ff5_factor_data,
  c("Mkt_RF", "SMB5", "HML", "RMW", "CMA"),
  "FF5"
)
sdf_ff5_second_stage <- fit_sdf_gmm_second_stage(sdf_ff5_first_stage)
sdf_ff5_j_tests <- gmm_j_test_table(sdf_ff5_first_stage, sdf_ff5_second_stage)

sdf_gmm_model_tests <- bind_rows(
  sdf_ff3_j_tests,
  sdf_ff4_j_tests,
  sdf_ff5_j_tests
)

# Historical mixed-source FF5 J was 54.30082718859264; the adopted native-file
# control below was evaluated separately before changing this implementation.
result_controls <- tibble(
  result = c(
    "FF3 second-stage J",
    "FF3 plus momentum second-stage J",
    "FF5 second-stage J",
    "FF3 first-stage RMSE (pp)",
    "FF3 second-stage RMSE (pp)"
  ),
  computed_value = c(
    sdf_ff3_j_tests |>
      filter(stage == "Second-stage GMM (W = S^-1)") |>
      pull(j_statistic),
    sdf_ff4_j_tests |>
      filter(stage == "Second-stage GMM (W = S^-1)") |>
      pull(j_statistic),
    sdf_ff5_j_tests |>
      filter(stage == "Second-stage GMM (W = S^-1)") |>
      pull(j_statistic),
    sdf_ff3_first_stage$summary_table$rmse_percent,
    sdf_ff3_second_stage$summary_table$rmse_percent
  ),
  approved_crsp_202607_reference = c(
    95.25405041363898,
    37.6821115702854,
    54.302009041950676,
    0.1628788280724209,
    0.1730315799179909
  )
) |>
  mutate(
    difference = computed_value - approved_crsp_202607_reference,
    matches_reference = abs(difference) < 1e-7
  )

if (
  all(ff_source_manifest$crsp_version == "202607") &&
    !all(result_controls$matches_reference)
) {
  stop("The CRSP 202607 HAC estimation results do not match the independent reference controls.")
}

result_snapshot_dirs <- unique(ff_source_manifest$snapshot_dir)

sdf_gmm_model_tests |>
  mutate(across(where(is.numeric), ~ round(.x, 6)),
         p_value = sdf_gmm_model_tests$p_value) |>
  asset_capture_table(
    caption = "SDF-GMM tests across FF3, FF3 plus momentum, and FF5. The identity criterion uses squared decimal moment errors. The HAC criterion and J are dimensionless.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

sdf_gmm_coefficients <- bind_rows(
  sdf_ff3_first_stage$coefficient_table,
  sdf_ff3_second_stage$coefficient_table,
  sdf_ff4_first_stage$coefficient_table,
  sdf_ff4_second_stage$coefficient_table,
  sdf_ff5_first_stage$coefficient_table,
  sdf_ff5_second_stage$coefficient_table
)

sdf_gmm_coefficients |>
  mutate(across(where(is.numeric), ~ round(.x, 6))) |>
  asset_capture_table(
    caption = "SDF-GMM loadings and standard errors across models using monthly decimal factor inputs.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

result_controls |>
  mutate(across(c(computed_value, approved_crsp_202607_reference, difference), ~ round(.x, 10))) |>
  asset_capture_table(
    caption = "Checks against adopted CRSP 202607 HAC results (native FF5). J is dimensionless and RMSE is in monthly percentage points.",
    col.names = c(
      "Result",
      "Computed value",
      "CRSP 202607 HAC reference",
      "Difference",
      "Match"
    ),
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- asset-compare-cross-sectional-methods ----
comparison_methods <- bind_rows(
  cross_section_aug |>
    transmute(
      symbol,
      method = "Beta-method cross-section",
      observed_percent = ERe_percent,
      fitted_percent = .fitted,
      pricing_error_percent = ERe_percent - .fitted
    ),
  sdf_ff3_first_stage$fit_table |>
    transmute(
      symbol,
      method = "First-stage SDF-GMM",
      observed_percent,
      fitted_percent,
      pricing_error_percent
    ),
  sdf_ff3_second_stage$fit_table |>
    transmute(
      symbol,
      method = "Second-stage SDF-GMM",
      observed_percent,
      fitted_percent,
      pricing_error_percent
    )
) |>
  left_join(portfolio_label_tbl, by = "symbol")

method_error_summary <- comparison_methods |>
  group_by(method) |>
  summarise(
    rmse_percent = sqrt(mean(pricing_error_percent^2)),
    mae_percent = mean(abs(pricing_error_percent)),
    max_abs_error_percent = max(abs(pricing_error_percent)),
    .groups = "drop"
  )

method_error_summary |>
  mutate(across(where(is.numeric), ~ round(.x, 4))) |>
  asset_capture_table(
    caption = "FF3 average-return and SDF pricing-moment error statistics in monthly percentage points.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

comparison_methods |>
  mutate(
    method = recode(
      method,
      "Beta-method cross-section" = "Beta",
      "First-stage SDF-GMM" = "SDF 1",
      "Second-stage SDF-GMM" = "SDF 2"
    )
  ) |>
  filter(
    symbol %in% (
      comparison_methods |>
        distinct(symbol) |>
        arrange(symbol) |>
        slice(c(1:5, (n() - 4):n())) |>
        pull(symbol)
    )
  ) |>
  mutate(method = factor(method, levels = c("Beta", "SDF 1", "SDF 2"))) |>
  select(symbol, method, observed_percent, fitted_percent, pricing_error_percent) |>
  arrange(symbol, method) |>
  mutate(across(where(is.numeric), ~ round(.x, 4))) |>
  asset_capture_table(
    caption = "Selected FF3 portfolios. The Beta method fits mean monthly returns and SDF fits report monthly Db components. Errors retain their respective return or moment scale.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- fig-ff3-method-fitted-comparison ----
asset_plots[["fig-ff3-method-fitted-comparison"]] <- {
method_limits <- range(
  c(comparison_methods$observed_percent, comparison_methods$fitted_percent),
  na.rm = TRUE
) * c(0.95, 1.05)

comparison_methods |>
  ggplot(aes(fitted_percent, observed_percent)) +
  geom_abline(slope = 1, intercept = 0, linetype = 2, color = "#D55E00", linewidth = 0.65, alpha = 0.7) +
  geom_point(size = 1.25, color = "#235579", alpha = 0.85) +
  ggrepel::geom_text_repel(aes(label = symbol), size = 2.65,
    seed = 13, max.overlaps = Inf, min.segment.length = 0, segment.alpha = 0.25,
    box.padding = 0.35, point.padding = 0.18,
    max.time = Inf, max.iter = 20000) +
  facet_wrap(~ method, ncol = 1) +
  coord_fixed(ratio = 0.42, xlim = method_limits, ylim = method_limits, clip = "off") +
  labs(
    x = "Fitted mean / D b component (%)",
    y = "Observed average excess return (%)"
  ) +
  judgment_figure_theme(base_size = 11) +
  theme(strip.text = element_text(size = 10), panel.spacing = grid::unit(16, "pt"),
    plot.margin = margin(6, 12, 5, 6))
}
asset_plots[["fig-ff3-method-fitted-comparison"]]


## ---- fig-ff3-pricing-errors-by-portfolio ----
asset_plots[["fig-ff3-pricing-errors-by-portfolio"]] <- {
portfolio_order <- portfolio_label_tbl |>
  arrange(Size, Value) |>
  pull(symbol)

comparison_methods |>
  mutate(symbol = factor(symbol, levels = portfolio_order)) |>
  ggplot(aes(symbol, pricing_error_percent, color = method)) +
  geom_hline(yintercept = 0, color = "gray60", linewidth = 0.5) +
  geom_point(size = 2.1, position = position_dodge(width = 0.55)) +
  coord_flip() +
  labs(
    x = "Portfolio",
    y = "Return / moment error (pp)",
    color = NULL
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom") +
  guides(color = guide_legend(ncol = 1))
}
asset_plots[["fig-ff3-pricing-errors-by-portfolio"]]


## ---- asset-pricing-error-characteristics ----
pricing_error_long <- comparison_methods |>
  transmute(
    symbol,
    Size,
    Value,
    method,
    pricing_error = pricing_error_percent
  )

largest_pricing_errors <- pricing_error_long |>
  group_by(method) |>
  slice_max(abs(pricing_error), n = 5, with_ties = FALSE) |>
  ungroup() |>
  arrange(method, desc(abs(pricing_error)))

largest_by_method <- pricing_error_long |>
  group_by(method) |>
  slice_max(abs(pricing_error), n = 1, with_ties = FALSE) |>
  ungroup()

largest_pricing_errors |>
  mutate(pricing_error = round(pricing_error, 4)) |>
  asset_capture_table(
    caption = "Largest errors by absolute magnitude in monthly percentage points for the Beta return and SDF moment fits.",
    row.names = FALSE
  ) |>
  asset_table_result(latex_options = "HOLD_position")

## ---- fig-pricing-errors-characteristics ----
asset_plots[["fig-pricing-errors-characteristics"]] <- {
pricing_error_long |>
  mutate(
    method = recode(
      method,
      "Beta-method cross-section" = "Beta method",
      "First-stage SDF-GMM" = "SDF-GMM stage 1",
      "Second-stage SDF-GMM" = "SDF-GMM stage 2"
    ),
    method = factor(
      method,
      levels = c("Beta method", "SDF-GMM stage 1", "SDF-GMM stage 2")
    )
  ) |>
  ggplot(aes(Value, Size, fill = pricing_error)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(aes(label = scales::number(pricing_error, accuracy = 0.01)), size = 3) +
  facet_wrap(~ method, ncol = 1) +
  scale_fill_gradient2(
    low = "#2C7FB8",
    mid = "white",
    high = "#D55E00",
    midpoint = 0,
    labels = scales::number_format(accuracy = 0.01)
  ) +
  labs(
    x = "Book-to-market portfolio",
    y = "Size portfolio",
    fill = "Return / moment error (pp)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "right",
    strip.text = element_text(size = 10)
  )
}
asset_plots[["fig-pricing-errors-characteristics"]]

## ---- asset-industry-transfer ----
industry_manifest <- readr::read_csv(file.path(asset_data_dir, "industry-manifest.csv"),
  col_types = cols(.default = col_character()), show_col_types = FALSE)
industry_dir <- dirname(sub("^data/", "", industry_manifest$archive_zip[[1L]]))
industry_archive <- load_ff_reference(industry_manifest$url[[1L]], skip = 11,
  source_id = "industries_12", manifest = industry_manifest, reference_dir = industry_dir)
industry_source <- industry_archive$metadata
industry_symbols <- c("NoDur", "Durbl", "Manuf", "Enrgy", "Chems", "BusEq",
  "Telcm", "Utils", "Shops", "Hlth", "Money", "Other")
industry_monthly <- parse_ff_monthly(industry_archive$data)
stopifnot(identical(names(industry_monthly)[-1L], industry_symbols))
industry_excess <- industry_monthly |>
  semi_join(ff_common_dates, by = "date") |>
  pivot_longer(-date, names_to = "symbol", values_to = "returns") |>
  inner_join(ff3 |> rename(SMB3 = SMB), by = "date") |>
  mutate(Re = returns - RF)
stopifnot(nrow(industry_excess) == 12L * 690L,
  !anyDuplicated(industry_excess[c("date", "symbol")]),
  all(is.finite(industry_excess$returns)), all(industry_excess$returns > -0.9999))

transfer_size_betas <- asset_betas_and_means(ff3_common, portfolio_ff3_common, ff3_factors)
transfer_lambda <- coef(lm(mean_excess ~ Mkt_RF + SMB3 + HML, data = transfer_size_betas))
transfer_sdf_first <- fit_sdf_gmm_first_stage(ff3_common, ff3_factors, "FF3, common")
transfer_sdf_second <- fit_sdf_gmm_second_stage(transfer_sdf_first)
transfer_sdf_coefficients <- list(transfer_sdf_first$b, transfer_sdf_second$b)

transfer_industry_input <- prepare_sdf_gmm_inputs(industry_excess, ff3_factors)
transfer_size_input <- transfer_sdf_first$inputs
stopifnot(identical(transfer_size_input$dates, transfer_industry_input$dates),
  identical(transfer_size_input$factor_matrix, transfer_industry_input$factor_matrix),
  transfer_size_input$months == 690L, transfer_size_input$n_assets == 25L,
  transfer_industry_input$n_assets == 12L)
industry_betas <- asset_betas_and_means(industry_excess,
  fit_factor_model(industry_excess, Re ~ Mkt_RF + SMB3 + HML), ff3_factors)
industry_transfer_errors <- asset_transfer_errors(transfer_industry_input,
  industry_betas, transfer_lambda, transfer_sdf_coefficients)
size_transfer_errors <- asset_transfer_errors(transfer_size_input,
  transfer_size_betas, transfer_lambda, transfer_sdf_coefficients)
transfer_coefficients <- tibble(term = names(transfer_lambda), beta = unname(transfer_lambda),
  sdf_first = c(NA_real_, unname(transfer_sdf_coefficients[[1L]])),
  sdf_second = c(NA_real_, unname(transfer_sdf_coefficients[[2L]])))

transfer_error_columns <- c("beta_error_pp", "sdf1_error_pp", "sdf2_error_pp")
transfer_rmse <- function(errors, portfolio_set) {
  errors |>
    summarise(across(all_of(transfer_error_columns), ~ sqrt(mean(.x^2)))) |>
    mutate(symbol = portfolio_set, .before = 1L)
}
industry_transfer_table <- bind_rows(
  industry_transfer_errors |> select(symbol, all_of(transfer_error_columns)),
  transfer_rmse(size_transfer_errors, "RMSE: 25 size–value"),
  transfer_rmse(industry_transfer_errors, "RMSE: 12 industries"))

## ---- asset-cochrane-capm-example ----
beta_comparison <- common_beta_comparison(
  portfolio_factor_data, c("Mkt_RF", "SMB3", "HML"))
capm_corner_example <- beta_comparison$capm_corners

## ---- asset-cochrane-beta-comparison ----
beta_prices <- beta_comparison$prices
beta_fit_summary <- beta_comparison$summary
beta_contributions <- beta_comparison$contributions
beta_selected <- beta_comparison$selected
stopifnot(max(abs(100 * beta_comparison$free - coef(cross_section_fit))) < 1e-10)
alpha_hac <- joint_alpha_hac(beta_comparison)
beta_precision <- two_pass_hac_precision(beta_comparison, cross_section_fit)

## ---- asset-cochrane-sdf-bridge ----
sdf_bridge_first <- sdf_beta_bridge(sdf_ff3_first_stage, sdf_ff3_first_stage$b)
sdf_bridge_table <- sdf_bridge_first$table

## ---- asset-cochrane-weighting ----
sdf_bridge_second <- sdf_beta_bridge(sdf_ff3_first_stage, sdf_ff3_second_stage$b)
weighting_example <- correlated_error_example()
weighting_stage_comparison <- gmm_j_test_table(sdf_ff3_first_stage, sdf_ff3_second_stage)

## ---- asset-cochrane-momentum ----
momentum_increment <- momentum_increment_comparison(
  sdf_ff4_first_stage, sdf_ff4_second_stage, portfolio_factor_data)

## ---- asset-ff3-return-errors ----
# The estimates stay fixed. Convert each SDF moment to a return error with
# that candidate's own mean, then compare fitted means on identical portfolios.
ff3_return_errors <- local({
  beta <- beta_comparison
  a <- sdf_ff3_first_stage$inputs
  stopifnot(identical(a$dates, beta$inputs$dates),
            identical(a$assets, beta$inputs$assets),
            identical(a$factor_matrix, beta$inputs$factor_matrix),
            identical(a$returns_matrix, beta$inputs$returns_matrix))
  y <- a$mean_returns
  row_set <- function(label, errors, mean_m = NA_real_, moments = NA_real_) {
    tibble(method = label, symbol = a$assets,
      observed_percent = 100 * y, fitted_percent = 100 * (y - errors),
      return_error_pp = 100 * errors, mean_m = mean_m,
      raw_moment_pp = 100 * moments)
  }
  from_sdf <- function(label, bridge) {
    m <- 1 - drop(a$factor_matrix %*% bridge$b)
    g <- colMeans(a$returns_matrix * m)
    stopifnot(is.finite(bridge$mean_m), abs(bridge$mean_m) > 1e-8,
              abs(mean(m) - bridge$mean_m) < 1e-12,
              max(abs(g - bridge$moment_errors)) < 1e-12)
    errors <- g / bridge$mean_m
    stopifnot(max(abs(y - errors - bridge$beta_fitted)) < 1e-12,
              max(abs(beta$B - bridge$B)) < 1e-12)
    row_set(label, errors, bridge$mean_m, g)
  }
  result <- bind_rows(
    row_set("Beta, free intercept", beta$errors[, "Free intercept"]),
    row_set("Beta, zero intercept", beta$errors[, "Zero intercept"]),
    from_sdf("SDF, identity", sdf_bridge_first),
    from_sdf("SDF, HAC", sdf_bridge_second))
  # The plotted series use the original units and a different row order.
  labels <- c("Beta-method cross-section" = "Beta, free intercept",
              "First-stage SDF-GMM" = "SDF, identity",
              "Second-stage SDF-GMM" = "SDF, HAC")
  for (label in names(labels)) {
    original <- comparison_methods[comparison_methods$method == label, ]
    ordered <- original[match(a$assets, original$symbol), ]
    current <- result[result$method == labels[[label]], ]
    gap <- if (is.na(current$mean_m[1])) current$return_error_pp else current$raw_moment_pp
    stopifnot(identical(ordered$symbol, a$assets),
              max(abs(ordered$observed_percent - current$observed_percent)) < 1e-10,
              max(abs(ordered$pricing_error_percent - gap)) < 1e-10)
  }
  result
})

ff3_return_summary <- ff3_return_errors |>
  group_by(method) |>
  summarise(rmse_pp = sqrt(mean(return_error_pp^2)),
            mae_pp = mean(abs(return_error_pp)),
            maximum_pp = max(abs(return_error_pp)),
            small_spread_pp = fitted_percent[symbol == "SMALL HiBM"] -
                              fitted_percent[symbol == "SMALL LoBM"],
            .groups = "drop") |>
  arrange(match(method, unique(ff3_return_errors$method)))

ff3_small_spread <- local({
  beta <- beta_comparison
  difference <- beta$B["SMALL HiBM", ] - beta$B["SMALL LoBM", ]
  prices <- rbind(beta$free[-1], beta$zero,
                  sdf_bridge_first$lambda, sdf_bridge_second$lambda)
  parts <- 100 * sweep(prices, 2, difference, "*")
  stopifnot(max(abs(rowSums(parts) - ff3_return_summary$small_spread_pp)) < 1e-10)
  tibble(method = ff3_return_summary$method, market_pp = parts[, 1],
    size_pp = parts[, 2], value_pp = parts[, 3], fitted_pp = rowSums(parts),
    observed_pp = 100 * (beta$y["SMALL HiBM"] - beta$y["SMALL LoBM"]))
})

ff3_error_concentration <- local({
  e <- ff3_return_errors |>
    filter(method %in% c("SDF, identity", "SDF, HAC")) |>
    select(symbol, method, return_error_pp) |>
    pivot_wider(names_from = method, values_from = return_error_pp)
  share <- function(x) x[e$symbol == "SMALL LoBM"]^2 / sum(x^2)
  tibble(smaller_absolute_error = sum(abs(e[["SDF, HAC"]]) < abs(e[["SDF, identity"]])),
         small_growth_share_identity = share(e[["SDF, identity"]]),
         small_growth_share_hac = share(e[["SDF, HAC"]]))
})
