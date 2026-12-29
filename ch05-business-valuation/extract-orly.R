# Extract the ORLY annual history from the filing actually available at the decision.
# The inputs are local snapshots of the EDGAR JSON responses and original inline 10-K.
orly_frozen_dir <- local({
  script_arg <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
  source_paths <- vapply(sys.frames(), function(frame) {
    if (is.null(frame$ofile)) "" else as.character(frame$ofile)[1]
  }, character(1))
  script <- tail(c(script_arg, source_paths[nzchar(source_paths)]), 1)
  if (length(script)) normalizePath(file.path(dirname(script), "data"), mustWork = FALSE)
  else ""
})
extract_orly <- function(directory, output_dir = directory) {
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  output_dir <- normalizePath(output_dir, mustWork = TRUE)
  files <- file.path(output_dir, c("orly_history.csv", "notes.csv", "orly_xbrl_map.csv"))
  existing <- files[file.exists(files)]
  targets <- c(output_dir, if (length(existing)) normalizePath(existing, mustWork = TRUE))
  if (nzchar(orly_frozen_dir) && any(targets == orly_frozen_dir |
                                    startsWith(targets, paste0(orly_frozen_dir, "/")))) {
    stop("Choose an extraction output directory outside the frozen data.")
  }
  accession <- "0000898173-26-000009"
  cik <- "0000898173"
  filing_url <- "https://www.sec.gov/Archives/edgar/data/898173/000089817326000009/orly-20251231x10k.htm"
  year_end <- "2025-12-31"
  decision_utc <- as.POSIXct("2026-03-04 21:00:00", tz = "UTC")
  manifest <- jsonlite::fromJSON(file.path(directory, "submissions.json"))
  submission <- subset(as.data.frame(manifest$filings$recent), accessionNumber == accession)
  stopifnot(nrow(submission) == 1, submission$form == "10-K", submission$reportDate == year_end)
  accepted <- as.POSIXct(gsub("T", " ", submission$acceptanceDateTime),
                         format = "%Y-%m-%d %H:%M:%OS", tz = "UTC")
  stopifnot(accepted < decision_utc)
  facts <- jsonlite::fromJSON(file.path(directory, "facts.json"), simplifyVector = FALSE)$facts

  # Verify each requested consolidated fact independently against the original
  # filing rather than allowing an API frame or a later accession to choose it.
  filing <- xml2::read_html(file.path(directory, "orly-2025.htm"))
  contexts <- xml2::xml_find_all(filing, "//*[local-name()='xbrli:context']")
  context_date <- function(n, field) {
    xml2::xml_text(xml2::xml_find_first(n, paste0(".//*[local-name()='xbrli:", field, "']")))
  }
  periods <- data.frame(
    context = xml2::xml_attr(contexts, "id"),
    start = context_date(contexts, "startdate"),
    ending = context_date(contexts, "enddate"),
    instant = context_date(contexts, "instant"),
    consolidated = is.na(xml2::xml_name(xml2::xml_find_first(contexts, ".//*[local-name()='xbrldi:explicitmember']")))
  )
  nodes <- xml2::xml_find_all(filing, "//*[local-name()='ix:nonfraction']")
  signed_number <- function(n) {
    raw <- gsub(",", "", xml2::xml_text(n), fixed = TRUE)
    raw[raw == "—"] <- "0"
    scale <- as.numeric(xml2::xml_attr(n,"scale"))
    scale[is.na(scale)] <- 0
    negative <- !is.na(xml2::xml_attr(n, "sign")) & xml2::xml_attr(n, "sign") == "-"
    as.numeric(raw) * 10^scale * ifelse(negative, -1, 1)
  }
  node_tags <- xml2::xml_attr(nodes, "name")
  period_map <- match(xml2::xml_attr(nodes, "contextref"), periods$context)
  same_period <- function(start, end) {
    in_period <- if (is.na(start)) periods$instant == end else periods$start == start & periods$ending == end
    in_period[is.na(in_period)] <- FALSE
    periods$consolidated & in_period
  }
  rows <- list()
  one <- function(variable, tag, unit, end, start = NA_character_, where) {
    key <- strsplit(tag, ":", fixed = TRUE)[[1]]
    fact_rows <- facts[[key[1]]][[key[2]]]$units[[unit]]
    matched <- Filter(function(r) identical(r$accn, accession) && identical(r$end,end) &&
                      identical(if(is.null(r$start)) NA_character_ else r$start,start), fact_rows)
    api <- unique(vapply(matched, function(r) as.numeric(r$val), numeric(1)))
    ix <- which(node_tags == tag & same_period(start,end)[period_map])
    direct <- unique(signed_number(nodes[ix]))
    if (length(api) != 1 || length(direct) != 1 || !isTRUE(all.equal(api, direct, tolerance = 1e-14))) {
      stop("Mismatched fact ", variable, " ", tag, " ", end,
           " (API ", paste(api, collapse = ","), ", 10-K ", paste(direct, collapse = ","), ").")
    }
    rows[[length(rows)+1L]] <<- data.frame(
      variable, tag, raw_value = api, unit, start, end, accession, filed = submission$filingDate,
      accepted_utc = submission$acceptanceDateTime, source = paste0(filing_url, "#", xml2::xml_attr(nodes[ix[1]], "id")),
      location = where, html_consolidated_match = TRUE
    )
    if (unit == "USD") api / 1e6 else api
  }
  income_tags <- c(
    revenue = "RevenueFromContractWithCustomerExcludingAssessedTax",
    cogs = "CostOfGoodsAndServicesSold", sga = "SellingGeneralAndAdministrativeExpense",
    ebit = "OperatingIncomeLoss", pretax = "IncomeLossFromContinuingOperationsBeforeIncomeTaxesExtraordinaryItemsNoncontrollingInterest",
    tax = "IncomeTaxExpenseBenefit", net_income = "NetIncomeLoss", da = "DepreciationDepletionAndAmortization",
    capex = "PaymentsToAcquirePropertyPlantAndEquipment", cash_flow_ops = "NetCashProvidedByUsedInOperatingActivities"
  )
  balance_tags <- c(
    cash = "CashAndCashEquivalentsAtCarryingValue", receivables = "AccountsReceivableNetCurrent",
    inventory = "InventoryNet", trade_ap = "AccountsPayableCurrent", equity = "StockholdersEquity",
    assets = "Assets", debt_noncurrent = "LongTermDebtNoncurrent"
  )
  usd_fact <- function(variable, tag, end, start = NA_character_, where) {
    one(variable, paste0("us-gaap:",tag),"USD",end,start,where)
  }
  fiscal_years <- 2023:2025
  extract_history <- function(year) {
    start <- sprintf("%d-01-01", year)
    end <- sprintf("%d-12-31", year)
    statement <- vapply(names(income_tags), function(variable) {
      page <- if (variable %in% c("da","capex","cash_flow_ops")) "Consolidated Statements of Cash Flows p.49" else "Consolidated Statements of Income p.46"
      usd_fact(variable,income_tags[[variable]],end,start,page)
    },numeric(1))
    balance <- if (year == 2023) setNames(rep(NA_real_,length(balance_tags)),names(balance_tags)) else {
      vapply(names(balance_tags),function(variable) {
        usd_fact(variable,balance_tags[[variable]],end,where="Consolidated Balance Sheets p.45")
      },numeric(1))
    }
    op_lease_liability <- if (year == 2023) NA_real_ else sum(vapply(
      c("OperatingLeaseLiabilityCurrent","OperatingLeaseLiabilityNoncurrent"),
      function(tag) usd_fact(tag,tag,end,where="Consolidated Balance Sheets p.45"), numeric(1)
    ))
    lease_cost <- usd_fact("op_rent","OperatingLeaseCost",end,start,"Note 6 p.59, fixed operating lease cost line")
    # The original classified balance sheet does not present current borrowings.
    # Note 9 reconciles the entire funded carrying amount to the noncurrent line.
    debt_current <- if (year == 2023) NA_real_ else {
      principal <- usd_fact("principal","DebtInstrumentCarryingAmount",end,where="Note 9 p.62, total principal label")
      discounts <- usd_fact("issuance_costs_and_discount","DebtInstrumentUnamortizedDiscountPremiumAndDebtIssuanceCostsNet",end,where="Note 9 p.62")
      remainder <- principal-discounts-balance[["debt_noncurrent"]]
      stopifnot(abs(remainder) < 1e-9)
      0
    }
    c(year=year,statement,balance,debt_current=debt_current,op_lease_liability=op_lease_liability,op_rent=lease_cost)
  }
  history <- as.data.frame(do.call(rbind, lapply(fiscal_years, extract_history)))
  order <- c("year",names(income_tags),"cash","receivables","inventory","trade_ap","equity","assets",
             "debt_current","debt_noncurrent","op_lease_liability","op_rent")
  history <- history[,order]
  stopifnot(all(abs(history$revenue-history$cogs-history$sga-history$ebit) < 1e-8),
            all(abs(history$pretax-history$tax-history$net_income) < 1e-8))

  # The cash flow statement shows the opening balance even for the earliest
  # comparative year. Keep those cash flow checks separate from balance-sheet data.
  cash_flow_location <- "Consolidated Statements of Cash Flows p.49"
  for (year in fiscal_years) {
    end <- sprintf("%d-12-31", year)
    start <- sprintf("%d-01-01", year)
    prior_end <- sprintf("%d-12-31", year - 1L)
    investing <- usd_fact("cash_flow_investing", "NetCashProvidedByUsedInInvestingActivities",
                          end, start, cash_flow_location)
    financing <- usd_fact("cash_flow_financing", "NetCashProvidedByUsedInFinancingActivities",
                          end, start, cash_flow_location)
    currency <- usd_fact("cash_flow_currency",
                         "EffectOfExchangeRateOnCashCashEquivalentsRestrictedCashAndRestrictedCashEquivalentsIncludingDisposalGroupAndDiscontinuedOperations",
                         end, start, cash_flow_location)
    change <- usd_fact("cash_flow_change", "CashCashEquivalentsRestrictedCashAndRestrictedCashEquivalentsPeriodIncreaseDecreaseIncludingExchangeRateEffect",
                       end, start, cash_flow_location)
    total <- "CashCashEquivalentsRestrictedCashAndRestrictedCashEquivalents"
    opening <- usd_fact("cash_flow_opening", total, prior_end, where = cash_flow_location)
    ending <- usd_fact("cash_flow_ending", total, end, where = cash_flow_location)
    cfo <- history$cash_flow_ops[history$year == year]
    stopifnot(abs(cfo + investing + financing + currency - change) < 1e-8,
              abs(opening + change - ending) < 1e-8)
    if (year > 2023L) stopifnot(ending == history$cash[history$year == year])
  }

  # File-specific values in printed notes are recorded with their location and scale.
  # Notes anchored in XBRL are verified through both JSON and the inline source.
  note_rows <- list()
  add <- function(variable,value,unit,location,as_of = year_end,source = filing_url) {
    note_rows[[length(note_rows)+1L]] <<- data.frame(variable,value,unit,source,as_of,location)
  }
  read_usd_note <- function(variable,tag,location,end=year_end,start=NA_character_) {
    add(variable,usd_fact(variable,tag,end,start,location),"USD millions",location,end)
  }
  read_usd_note("goodwill","Goodwill","Consolidated Balance Sheets p.45")
  read_usd_note("net_ppe","PropertyPlantAndEquipmentNet","Consolidated Balance Sheets p.45")
  read_usd_note("supplier_receivable","NontradeReceivablesCurrent","Consolidated Balance Sheets p.45")
  read_usd_note("total_current_liabilities","LiabilitiesCurrent","Consolidated Balance Sheets p.45")
  read_usd_note("retained_deficit","RetainedEarningsAccumulatedDeficit","Consolidated Balance Sheets p.45")
  read_usd_note("lease_rou_assets","OperatingLeaseRightOfUseAsset","Consolidated Balance Sheets p.45")
  read_usd_note("supplier_finance","SupplierFinanceProgramObligation","Note 8 p.62")
  read_usd_note("supplier_finance_2024","SupplierFinanceProgramObligation","Note 8 p.62","2024-12-31")
  read_usd_note("supplier_finance_2023","SupplierFinanceProgramObligation","Note 8 p.62","2023-12-31")
  read_usd_note("debt_principal","DebtInstrumentCarryingAmount","Note 9 p.62")
  read_usd_note("debt_due_2026","LongTermDebtMaturitiesRepaymentsOfPrincipalInNextTwelveMonths","Note 9 p.62, includes commercial paper")
  read_usd_note("interest_expense","InterestExpenseDebt","Consolidated Statements of Income p.46",start="2025-01-01")
  read_usd_note("share_repurchase_cash","PaymentsForRepurchaseOfCommonStock","Consolidated Statements of Cash Flows p.49",start="2025-01-01")
  read_usd_note("income_taxes_paid","IncomeTaxesPaidNet","Consolidated Statements of Cash Flows p.49",start="2025-01-01")
  read_usd_note("sbc_tax_benefit_signed","EffectiveIncomeTaxRateReconciliationShareBasedCompensationExcessTaxBenefitAmount","Note 17 p.70",start="2025-01-01")
  read_usd_note("net_lease_cost","LeaseCost","Note 6 p.59",start="2025-01-01")
  read_usd_note("operating_lease_cash","OperatingLeasePayments","Note 6 p.59",start="2025-01-01")
  # Dimensional tables and prose fields need the original filing, not consolidated
  # companyfacts. The titles, numeric displays and date conventions are retained.
  add("inventory_replacement_cost_approx",6250,"USD millions","Note 1 p.51, replacement cost 6.25 billion stated to two decimals")
  add("inventory_replacement_cost_2024_approx",5320,"USD millions","Note 1 p.51, 5.32 billion","2024-12-31")
  add("senior_debt_book",5327.587,"USD millions","Note 3 p.56, senior notes carrying amount")
  add("senior_debt_fair",5308.675,"USD millions","Note 3 p.56, senior notes fair value (Level 2)")
  add("debt_market_proxy",5308.675+6016.904-5327.587,"USD millions","Derived. Note 3 fair fixed debt plus residual commercial-paper carrying as fair proxy")
  add("commercial_paper_face",690,"USD millions","Note 9 p.62")
  add("commercial_paper_rate",.03979,"decimal per year","Note 9 p.62, weighted-average variable borrowing rate")
  add("capitalized_interest",17.141,"USD millions","Item 7 p.38 covenant schedule (Note 1 rounds to 17.1)")
  add("finance_lease_disclosed",NA_real_,"USD millions","Note 6 pp.58–60 reports operating leases; no separately identified finance lease balance")
  add("stores",6585,"stores","Item 1 pp.3–4 and Item 7 p.33")
  add("stores_2024",6378,"stores","Item 7 p.33","2024-12-31")
  add("stores_2023",6157,"stores","Item 7 p.33","2023-12-31")
  add("store_openings_net",207,"stores","Item 7 p.35 and operating data")
  add("store_opening_low_2026",225,"stores","Item 7 p.35 management projection","2026-02-27")
  add("store_opening_high_2026",235,"stores","Item 7 p.35 management projection","2026-02-27")
  add("same_store_growth",.047,"decimal growth","Item 7 p.35 comparable U.S. store sales definition")
  add("same_store_growth_2024",.029,"decimal growth","Item 7 p.35 (U.S. stores; excludes leap day)","2024-12-31")
  add("professional_revenue",8651.746,"USD millions","Note 13 p.65, sales to professional service providers")
  add("diy_sales",8765.647,"USD millions","Note 13 p.65, sales to do-it-yourself customers")
  add("vast_auto_acquired_stores_2024",23,"stores","Item 7 pp.34–35, 2024 consolidation from acquisition","2024-01")
  add("company_non_gaap_fcf",1563.250,"USD millions","Item 7 p.39, separate net cash-to-company-FCF reconciliation")
  add("company_non_gaap_fcf_2024",1987.808,"USD millions","Item 7 p.39","2024-12-31")
  add("company_non_gaap_fcf_2023",1987.720,"USD millions","Item 7 p.39","2023-12-31")
  add("retc_fy25_liability",17.6,"USD millions","Note 17 p.70, part of other current liabilities")
  add("retc_fy24_liability",346.6,"USD millions","Note 17 p.70, part of other current liabilities","2024-12-31")
  add("retc_postyear_commitment",450,"USD millions","Note 15 p.68, conditional purchase of transferrable tax credits, stated approximately","2026-02-27")
  add("repurchased_2026_thru_filing",4.7,"million shares","Note 11 p.64, rounded","2026-02-27")
  add("repurchase_investment_2026_thru_filing",436.3,"USD millions","Note 11 p.64, rounded","2026-02-27")
  add("split_factor",15,"new shares per legacy share","Cover/Note 1 p.50, retrospectively applied to all comparative share counts","2025-06-10")
  read_usd_note("tax_expense","IncomeTaxExpenseBenefit","Consolidated Statements of Income p.46",start="2025-01-01")
  for (i in list(
    list("shares_latest","dei:EntityCommonStockSharesOutstanding","shares","2026-02-23",NA_character_,"10-K cover (as-of date, not a March 4 count)"),
    list("shares_fy25","us-gaap:CommonStockSharesOutstanding","shares",year_end,NA_character_,"Consolidated Balance Sheets p.45"),
    list("shares_diluted_fy25_average","us-gaap:WeightedAverageNumberOfDilutedSharesOutstanding","shares",year_end,"2025-01-01","Consolidated Statements of Income p.46; EPS denominator, not current equity share count"),
    list("shares_repurchase_fy25","us-gaap:StockRepurchasedAndRetiredDuringPeriodShares","shares",year_end,"2025-01-01","Note 11 p.64"),
    list("tax_rate_effective_reported","us-gaap:EffectiveIncomeTaxRateContinuingOperations","pure",year_end,"2025-01-01","Note 17 p.70, average reported, not marginal")
  )) {
    value <- do.call(one, c(i[1:4],list(start=i[[5]],where=i[[6]])))
    add(i[[1]],value,i[[3]],i[[6]],i[[4]])
  }
  notes <- do.call(rbind,note_rows)
  ledger <- unique(do.call(rbind,rows))

  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  write.csv(history,file.path(output_dir,"orly_history.csv"),row.names=FALSE,na="")
  write.csv(notes,file.path(output_dir,"notes.csv"),row.names=FALSE,na="")
  write.csv(ledger,file.path(output_dir,"orly_xbrl_map.csv"),row.names=FALSE,na="")
  cat("10-K acceptance",submission$acceptanceDateTime,"\n")
  cat("Matched",nrow(ledger),"fact/year records independently to the original 10-K.\n")
  cat("History checks Revenue - COGS - SG&A = EBIT; pre-tax - tax = net income.\n")
  cat("Cash flow ties including currency effects and opening balances pass for all three years.\n")
  print(history,row.names=FALSE)
  invisible(list(history = history, notes = notes, map = ledger))
}

if (sys.nframe() == 0L) {
  paths <- commandArgs(trailingOnly = TRUE)
  stopifnot(length(paths) %in% 1:2)
  extract_orly(paths[[1]], if (length(paths) == 2L) paths[[2]] else paths[[1]])
}
