# Judgment result index

In Judgment.Rproj use `open_result()` to select an editable example by caption, or enter the printed name directly inside the parentheses in quotes.
A **Result code** link points to a calculation, plotting block or export.
A **Chapter code** link opens the complete analysis when a direct link is unavailable.
Read **In the book** entries in the PDF. Run the corresponding chapter for its generated files.

## 1. Financial Data

| Result | Caption | Source |
| --- | --- | --- |
| Table 1.1 | First six default-window Apple observations. Prices are USD; volume is shares | [Chapter code](chapters/financial-data/analysis.R) |
| Table 1.2 | Final six default-window Apple observations. Prices are USD; volume is shares | [Chapter code](chapters/financial-data/analysis.R) |
| Figure 1.1 | Apple daily adjusted closing prices (USD per share) | [Result code](chapters/financial-data/analysis.R#L16) |
| Figure 1.2 | Apple adjusted closing prices with labeled axes | [Result code](chapters/financial-data/analysis.R#L20) |
| Figure 1.3 | Apple adjusted closing prices (right axis) and the S&P 500 price index (left axis) | [Result code](chapters/financial-data/analysis.R#L28) |
| Figure 1.4 | Apple daily high-low range and maximum observation | [Result code](chapters/financial-data/analysis.R#L62) |
| Table 1.3 | First ten observations of the Apple history requested from 1990; the complete series is in the results package. Prices are USD; volume is shares | [Chapter code](chapters/financial-data/analysis.R) |
| Table 1.4 | First ten rows of the monthly FANG aggregation; the complete aggregation is in FANG_monthly.csv | [Chapter code](chapters/financial-data/analysis.R) |
| Table 1.5 | First ten WTI observations in the frozen FRED response | [Chapter code](chapters/financial-data/analysis.R) |
| Figure 1.5 | WTI spot prices from the archived FRED series | [Result code](chapters/financial-data/analysis.R#L88) |
| Table 1.6 | Negative WTI observations in the frozen FRED response | [Chapter code](chapters/financial-data/analysis.R) |
| Figure 1.6 | USD/MXN exchange rate | [Result code](chapters/financial-data/analysis.R#L99) |
| Figure 1.7 | Density of the observed USD/MXN exchange rate | [Result code](chapters/financial-data/analysis.R#L105) |
| Figure 1.8 | US payroll employment, three-month change (%), with the source recession intervals | [Result code](chapters/financial-data/analysis.R#L148) |
| Table 1.7 | Two BLS employment releases for the same observation month. The source is seasonally adjusted total nonfarm employment, Table B-1 | [Result code](chapters/financial-data/analysis.R#L169) |
| Figure 1.9 | Apple daily closing prices, September 2015--December 2016 | [Result code](chapters/financial-data/analysis.R#L187) |
| Figure 1.10 | Apple candlestick chart | [Result code](chapters/financial-data/analysis.R#L196) |
| Figure 1.11 | Apple daily candlesticks, enlarged December 2016 view | [Result code](chapters/financial-data/analysis.R#L207) |
| Figure 1.12 | Apple closing prices and their 30-session simple moving average | [Result code](chapters/financial-data/analysis.R#L220) |
| Table 1.8 | Apple observations after the historical moving-average example. Prices are USD; volume is shares | [Result code](chapters/financial-data/analysis.R#L232) |
| Figure 1.13 | Apple closing prices and 30-session Bollinger Bands | [Result code](chapters/financial-data/analysis.R#L235) |
| Figure 1.14 | Apple RSI14 and on-balance volume over the archived September 2015--December 2016 history. OBV starts at zero; its axis is millions of shares | [Result code](chapters/financial-data/analysis.R#L257) |
| Table 1.9 | Apple closing price, SMA30, RSI14 (0--100) and on-balance volume on three observed dates | [Result code](chapters/financial-data/analysis.R#L253) |
| Figure 1.15 | Meta closing prices and their 60-session simple moving average | [Result code](chapters/financial-data/analysis.R#L274) |

## 2. Prices and Returns

| Result | Caption | Source |
| --- | --- | --- |
| Figure 2.1 | Daily adjusted stock prices on a common dollar scale, 2021--2025 | [Result code](chapters/prices-and-returns/analysis.R#L12) |
| Figure 2.2 | Daily adjusted stock prices by company, 2021--2025 | [Result code](chapters/prices-and-returns/analysis.R#L32) |
| Table 2.1 | Annual adjusted-price returns for the four companies, 2021--2025 | [Result code](chapters/prices-and-returns/analysis.R#L50) |
| Figure 2.3 | Annual adjusted-price returns by company, 2022--2025 | [Result code](chapters/prices-and-returns/analysis.R#L55) |
| Figure 2.4 | Value of USD 100 at annual closes by company, 2021--2025 | [Result code](chapters/prices-and-returns/analysis.R#L136) |
| Figure 2.5 | Value of USD 100 at monthly closes, 2021--2025 | [Result code](chapters/prices-and-returns/analysis.R#L196) |
| Figure 2.6 | Monthly adjusted-price returns by company, 2021--2025 | [Result code](chapters/prices-and-returns/analysis.R#L175) |
| Figure 2.7 | Value of USD 100 at monthly closes by company, 2021--2025 | [Result code](chapters/prices-and-returns/analysis.R#L231) |
| Figure 2.8 | Daily adjusted stock prices on a common dollar scale, revisited | [Result code](chapters/prices-and-returns/analysis.R#L272) |
| Table 2.2 | Largest drawdowns on the four USD 100 daily adjusted-close paths through December 2025. Days count from the valley to recovery | [Result code](chapters/prices-and-returns/analysis.R#L245) |
| Figure 2.9 | Monthly-return densities for the four companies, 2021--2025 | [Result code](chapters/prices-and-returns/analysis.R#L294) |
| Figure 2.10 | Monthly-return density by company, 2021--2025 | [Result code](chapters/prices-and-returns/analysis.R#L311) |
| Figure 2.11 | Monthly-return densities by calendar year, 2021--2025 | [Result code](chapters/prices-and-returns/analysis.R#L330) |
| Table 2.3 | Monthly return statistics for the four companies, 2021--2025. Mean, standard deviation and IQR are decimal returns; Mean / SD is dimensionless | [Result code](chapters/prices-and-returns/analysis.R#L355) |
| Figure 2.12 | Mean monthly return and monthly standard deviation, 2021--2025 | [Result code](chapters/prices-and-returns/analysis.R#L360) |
| Figure 2.13 | Simulated individual monthly returns and means of 60-month samples for two normal assets | [Result code](chapters/prices-and-returns/analysis.R#L396) |

## 3. Robotrader

| Result | Caption | Source |
| --- | --- | --- |
| Table 3.1 | Information available when the next direction is fixed after the preceding session closes | [Chapter code](chapters/robotrader/analysis.R) |
| Table 3.2 | SMA11 initialization and the 100-session trading period | [Chapter code](chapters/robotrader/analysis.R) |
| Figure 3.1 | AAPL closing prices over the 100-session trading period, 12 November 2024 to 8 April 2025 | [Result code](chapters/robotrader/analysis.R#L321) |
| Table 3.3 | Reference exposures over the common 100-session period; all use the same share-and-cash accounting and base cost rates | [Chapter code](chapters/robotrader/analysis.R) |
| Figure 3.2 | Empirical density of the 100 evaluation-period intraday returns and a normal reference matched to their sample mean and standard deviation | [Result code](chapters/robotrader/analysis.R#L356) |
| Figure 3.3 | SMA11 --- Hold until reversal in a 24-session extract, 27 January--28 February 2025. Faint B/S means no trade. Colored B/S opens a position: green/red denotes its complete gross gain/loss, known only at exit, including nights; blue denotes zero. Positions and exits are taken from the full 100-session record | [Chapter code](chapters/robotrader/analysis.R) |
| Figure 3.4 | SMA11 --- Hold until reversal over all 100 sessions, 12 November 2024--8 April 2025. Net wealth is opaque and gross wealth transparent in the same color; buy-and-hold is the continuous long reference. Wealth is normalized by initial capital. Small circles mark the final observation of each curve | [Chapter code](chapters/robotrader/analysis.R) |
| Figure 3.5 | All 24 SMA11 signals for sessions from 27 January to 28 February 2025. B is a long target and S a short target. Lower dates identify information sessions and upper dates execution sessions. Green and red classify the subsequent intraday direction, not the return of a maintained position | [Result code](chapters/robotrader/analysis.R#L412) |
| Table 3.4 | Account performance and completed positions over the same 100 sessions. Held denotes Hold until reversal. Position gains/losses and means are net; the account's total return is compounded | [Chapter code](chapters/robotrader/analysis.R) |
| Figure 3.6 | The two SMA11 execution policies over all 100 sessions, 12 November 2024--8 April 2025, on the same wealth scale. Each configuration has its own color; net wealth is opaque and gross wealth transparent in that same color. Small circles mark the final observation of each curve | [Chapter code](chapters/robotrader/analysis.R) |
| Table 3.5 | The forest's three inputs for the first evaluation session | [Chapter code](chapters/robotrader/analysis.R) |
| Table 3.6 | The forest's chronological training and evaluation samples, with initialization history | [Result code](chapters/robotrader/analysis.R#L176) |
| Figure 3.7 | AAPL training and evaluation history for the forest. The boundary separates 300 fitting sessions from the 100-session trading period already used by SMA11 | [Result code](chapters/robotrader/analysis.R#L327) |
| Table 3.7 | Weighted Gini impurity for two candidate cuts in a node with eight hypothetical observations | [Chapter code](chapters/robotrader/analysis.R) |
| Figure 3.8 | Two candidate Gini cuts for the same eight hypothetical observations. The left child includes values at or below the line. Up/Down labels reproduce the counts in the table | [Chapter code](chapters/robotrader/analysis.R) |
| Table 3.8 | Actual path through fitted tree 8 with information through 11 November and execution on 12 November 2024. Prior returns are decimals; relative volume is a ratio. Comparisons use unrounded objects | [Chapter code](chapters/robotrader/analysis.R) |
| Figure 3.9 | Actual tree 8, with the 11 November information vector's route to its vote for 12 November 2024 highlighted. Unvisited subtrees are collapsed, not deleted from the fitted model; their labels count terminal nodes, not observations. Prior-return thresholds are decimals; relative volume is a ratio | [Chapter code](chapters/robotrader/analysis.R) |
| Table 3.9 | Actual forest votes (out of 500), target sides (+1 long, -1 short) and subsequent intraday stock returns (%) | [Chapter code](chapters/robotrader/analysis.R) |
| Figure 3.10 | Random Forest --- Hold until reversal in a 24-session extract, 27 January--28 February 2025. Faint B/S maintains shares. Entry letters are green/red for the completed gross position gain/loss, including nights, and blue for zero. Exit outcomes are retrospective and verified in the full 100-session record, including exits beyond the window | [Chapter code](chapters/robotrader/analysis.R) |
| Figure 3.11 | Forest votes and daily target directions in the 24-session extract, 27 January--28 February 2025, rather than all 100 evaluation sessions. B requires more than 50% Up votes; S includes ties. Green and red classify the subsequent intraday direction, not the profit of a maintained position | [Result code](chapters/robotrader/analysis.R#L385) |
| Table 3.10 | Account performance and completed positions over the same 100 sessions. Held denotes Hold until reversal. Position gains/losses and means are net; the account's total return is compounded | [Chapter code](chapters/robotrader/analysis.R) |
| Figure 3.12 | The two Random Forest execution policies over all 100 sessions, 12 November 2024--8 April 2025, using the same fixed model and votes. Each configuration keeps its color; net wealth is opaque and gross wealth transparent. Small circles mark the final observation of each curve | [Chapter code](chapters/robotrader/analysis.R) |
| Table 3.11 | Actual and predicted intraday classes over 100 sessions. The realized Down class includes a zero return. Recall (%) divides correct predictions by the actual-class total for that row | [Chapter code](chapters/robotrader/analysis.R) |
| Figure 3.13 | Forest ROC from the stored Up vote fractions, with its majority-vote operating point and the fixed SMA11 point. Up is the positive class | [Result code](chapters/robotrader/analysis.R#L111) |
| Table 3.12 | Actual disagreements: stock movement and net intraday-account returns under the common share and commission conventions (%) | [Result code](chapters/robotrader/analysis.R#L293) |
| Figure 3.14 | Net wealth for the four configurations and buy-and-hold over all 100 sessions, 12 November 2024--8 April 2025. Each configuration retains its color; all robot paths use the same share, commission, dividend and borrowing conventions. Small circles mark the final observation of each curve | [Chapter code](chapters/robotrader/analysis.R) |
| Table 3.13 | Net returns within declared calendar subperiods (%), using ratios of the full account's recorded wealth; positions are not reset at the boundaries | [Chapter code](chapters/robotrader/analysis.R) |
| Table 3.14 | Additive net-account profit components, USD per USD 10,000 initial capital. Held denotes Hold until reversal. Each column reconciles to its net profit | [Chapter code](chapters/robotrader/analysis.R) |
| Table 3.15 | Selected realized account days. Old is the side carried into the opening; target is the signal executed or maintained at that opening. Net returns include all intervals and charges for that account day | [Chapter code](chapters/robotrader/analysis.R) |
| Table 3.16 | Dated maximum drawdowns of net wealth observed at session closes. Wealth is a multiple of initial capital (base 1); drawdown is a percentage. Held denotes Hold until reversal | [Chapter code](chapters/robotrader/analysis.R) |
| Table 3.17 | Retrospective sensitivity: remaining net return (%) / share of positive log growth removed (%). Held denotes Hold until reversal; recorded return factors are held fixed, not trades re-executed | [Chapter code](chapters/robotrader/analysis.R) |

## 4. Return Co-Movement and Beta

| Result | Caption | Source |
| --- | --- | --- |
| Figure 4.1 | Mastercard and Visa wealth indices based on log returns | [Result code](chapters/return-co-movement-and-beta/analysis.R#L8) |
| Table 4.1 | Final end-of-session values (USD) of the Mastercard and Visa investments, each starting from USD 100 | [Result code](chapters/return-co-movement-and-beta/analysis.R#L37) |
| Figure 4.2 | Mastercard and Visa daily log returns (%), 2015--2016 | [Result code](chapters/return-co-movement-and-beta/analysis.R#L45) |
| Figure 4.3 | Mastercard versus Visa daily log returns (decimal), 2015--2016 | [Result code](chapters/return-co-movement-and-beta/analysis.R#L68) |
| Table 4.2 | Mastercard and Visa daily log returns (decimal) on 22 April 2015 | [Result code](chapters/return-co-movement-and-beta/analysis.R#L113) |
| Figure 4.4 | Mastercard and Visa daily log returns (decimal), 2015--2016, with a one-to-one reference line | [Result code](chapters/return-co-movement-and-beta/analysis.R#L125) |
| Table 4.3 | Monthly simple adjusted-price stock returns (decimal), June 2012--November 2015. First ten of 420 rows; complete values are in the results package | [Result code](chapters/return-co-movement-and-beta/analysis.R#L167) |
| Table 4.4 | Monthly simple S&P 500 total returns (decimal), June 2012--November 2015. First ten of 42 rows; complete values are in the results package | [Result code](chapters/return-co-movement-and-beta/analysis.R#L183) |
| Table 4.5 | Monthly simple stock and market returns (decimal) on matching dates, June 2012--November 2015. First ten of 420 rows; complete values are in the results package | [Result code](chapters/return-co-movement-and-beta/analysis.R#L216) |
| Table 4.6 | Single-index estimates from June 2012--November 2015. Alpha is a monthly decimal return; beta is dimensionless and R-squared is a proportion | [Result code](chapters/return-co-movement-and-beta/analysis.R#L234) |
| Figure 4.5 | Monthly simple adjusted-price stock returns versus S&P 500 total returns (decimal), June 2012--November 2015 | [Result code](chapters/return-co-movement-and-beta/analysis.R#L239) |
| Table 4.7 | Annualized return and standard deviation (decimal), with the dimensionless CAGR / annualized SD ratio (zero risk-free rate), June 2012--November 2015 | [Result code](chapters/return-co-movement-and-beta/analysis.R#L267) |
| Figure 4.6 | Annualized risk-return comparison | [Result code](chapters/return-co-movement-and-beta/analysis.R#L275) |
| Figure 4.7 | CAGR divided by annualized volatility for 10 stocks (zero risk-free rate) | [Result code](chapters/return-co-movement-and-beta/analysis.R#L306) |
| Figure 4.8 | Equally weighted portfolio monthly returns | [Result code](chapters/return-co-movement-and-beta/analysis.R#L326) |
| Figure 4.9 | Month-end value of an initial USD 10,000 in the equally weighted portfolio, June 2012--November 2015 | [Result code](chapters/return-co-movement-and-beta/analysis.R#L353) |
| Table 4.8 | CAGR-to-annualized-volatility ratios and market betas for the ten stocks | [Result code](chapters/return-co-movement-and-beta/analysis.R#L384) |
| Figure 4.10 | Growth of USD 10,000 in the equal-weight, geometric-ratio-tilted and beta-tilted portfolios | [Result code](chapters/return-co-movement-and-beta/analysis.R#L434) |

## 5. Portfolio Allocation

| Result | Caption | Source |
| --- | --- | --- |
| Table 5.1 | Monthly FANG simple returns (decimals). First ten of 192 rows. The results package contains the full series. First ten of 192 rows; complete values are in the results package | [Result code](chapters/portfolio-allocation/analysis.R#L9) |
| Table 5.2 | First six monthly FANG returns in the portfolio matrix (decimals) | [Result code](chapters/portfolio-allocation/analysis.R#L18) |
| Table 5.3 | Correlation matrix of monthly FANG returns | [Result code](chapters/portfolio-allocation/analysis.R#L25) |
| Table 5.4 | FANG mean returns, volatilities and return-risk ratios. Mean and SD are monthly decimals. Mean/SD is unitless | [Result code](chapters/portfolio-allocation/analysis.R#L115) |
| Figure 5.1 | Mean monthly returns and volatility of the four FANG stocks | [Result code](chapters/portfolio-allocation/analysis.R#L120) |
| Figure 5.2 | FANG random-search portfolio. Both mean return and standard deviation are monthly decimals | [Result code](chapters/portfolio-allocation/analysis.R#L140) |
| Figure 5.3 | FANG random-search weights as decimal shares of portfolio capital | [Result code](chapters/portfolio-allocation/analysis.R#L166) |
| Table 5.5 | FANG stocks and random-search portfolio. Mean and SD are monthly decimals. Mean/SD is unitless | [Result code](chapters/portfolio-allocation/analysis.R#L193) |
| Figure 5.4 | FANG portfolio from the ROI optimization | [Result code](chapters/portfolio-allocation/analysis.R#L200) |
| Figure 5.5 | FANG ROI weights as decimal shares of portfolio capital | [Result code](chapters/portfolio-allocation/analysis.R#L225) |
| Table 5.6 | FANG stocks and random-search and ROI portfolios. Mean and SD are monthly decimals. Mean/SD is unitless | [Result code](chapters/portfolio-allocation/analysis.R#L252) |
| Table 5.7 | Return-risk comparison with the equal-weight benchmark. Mean and SD are monthly decimals. Mean/SD is unitless | [Result code](chapters/portfolio-allocation/analysis.R#L284) |
| Figure 5.6 | FANG ROI maximum-Sharpe weights as decimal shares of portfolio capital | [Result code](chapters/portfolio-allocation/analysis.R#L302) |
| Figure 5.7 | ROI maximum-Sharpe FANG allocation and equal-weight benchmark. Both mean return and standard deviation are monthly decimals | [Result code](chapters/portfolio-allocation/analysis.R#L320) |
| Table 5.8 | Return-risk comparison including the ROI maximum-Sharpe allocation. Mean and SD are monthly decimals. Mean/SD is unitless | [Result code](chapters/portfolio-allocation/analysis.R#L348) |
| Figure 5.8 | Simulated one-month returns of the FANG investment alternatives | [Result code](chapters/portfolio-allocation/analysis.R#L369) |
| Table 5.9 | Expected monthly returns and realized January 2017 returns of the random-search and ROI portfolios (decimals) | [Result code](chapters/portfolio-allocation/analysis.R#L400) |
| Figure 5.9 | Simulated one-month returns of the FANG alternatives, with the January 2017 realized returns in red | [Result code](chapters/portfolio-allocation/analysis.R#L405) |
| Table 5.10 | Monthly returns for the ten-stock universe (decimals). First ten of 692 rows. The results package contains the full series. First ten of 692 rows; complete values are in the results package | [Result code](chapters/portfolio-allocation/analysis.R#L437) |
| Figure 5.10 | Ten-stock random-search portfolio. Both mean return and standard deviation are monthly decimals | [Result code](chapters/portfolio-allocation/analysis.R#L467) |
| Figure 5.11 | Ten-stock random-search weights as decimal shares of portfolio capital | [Result code](chapters/portfolio-allocation/analysis.R#L507) |
| Figure 5.12 | Ten-stock ROI portfolio. Both mean return and standard deviation are monthly decimals | [Result code](chapters/portfolio-allocation/analysis.R#L518) |
| Figure 5.13 | Ten-stock ROI weights as decimal shares of portfolio capital | [Result code](chapters/portfolio-allocation/analysis.R#L555) |
| Table 5.11 | First six monthly returns after adding synthetic assets X and Y (decimals) | [Result code](chapters/portfolio-allocation/analysis.R#L578) |
| Table 5.12 | Correlations of monthly returns for FANG stocks and synthetic assets X and Y | [Result code](chapters/portfolio-allocation/analysis.R#L585) |
| Figure 5.14 | Two-asset opportunity set; the upper branch is efficient | [Result code](chapters/portfolio-allocation/analysis.R#L603) |
| Figure 5.15 | Two-asset opportunity set and the minimum-variance portfolio on the 1% weight grid | [Result code](chapters/portfolio-allocation/analysis.R#L642) |
| Figure 5.16 | Random-search portfolio with FANG and synthetic assets X and Y. Both mean return and standard deviation are monthly decimals | [Result code](chapters/portfolio-allocation/analysis.R#L696) |
| Table 5.13 | Return-risk comparison including the six-asset portfolio. Mean and SD are monthly decimals. Mean/SD is unitless | [Result code](chapters/portfolio-allocation/analysis.R#L739) |
| Table 5.14 | Final six monthly returns for the four asset-class indices (decimals) | [Result code](chapters/portfolio-allocation/analysis.R#L754) |
| Table 5.15 | Equal-weight asset-class benchmark. Annualized growth (CAGR) and SD are decimals. CAGR/SD is unitless | [Result code](chapters/portfolio-allocation/analysis.R#L769) |
| Figure 5.17 | Optimized asset-class weights at quarterly rebalances (decimal shares of portfolio capital) | [Result code](chapters/portfolio-allocation/analysis.R#L793) |
| Table 5.16 | Benchmark and rebalanced base strategy. Annualized growth (CAGR) and SD are decimals. CAGR/SD is unitless | [Result code](chapters/portfolio-allocation/analysis.R#L808) |
| Figure 5.18 | Box-constrained asset-class weights at quarterly rebalances (decimal shares of portfolio capital) | [Result code](chapters/portfolio-allocation/analysis.R#L826) |
| Table 5.17 | Benchmark, base and box-constrained strategies. Annualized growth (CAGR) and SD are decimals. CAGR/SD is unitless | [Result code](chapters/portfolio-allocation/analysis.R#L842) |
| Figure 5.19 | Asset-class performance from January 1985. Cumulative returns, monthly benchmark returns and drawdowns from each running peak are decimals | [Result code](chapters/portfolio-allocation/analysis.R#L847) |
| Figure 5.20 | Dispersion of cumulative and average annual log growth under independent annual returns | [Result code](chapters/portfolio-allocation/analysis.R#L858) |
| Table 5.18 | Full-history performance, 1980–2009. Annualized growth (CAGR) and SD are decimals. CAGR/SD is unitless. Pre-optimization policies differ | [Result code](chapters/portfolio-allocation/analysis.R#L895) |
| Table 5.19 | Initial and annual trade volumes as absolute notional per unit of capital. Annual volumes exclude initial purchases. Later rebalances count trade dates | [Result code](chapters/portfolio-allocation/analysis.R#L905) |
| Figure 5.21 | Supplementary asset-class performance, 1980--2009. Cumulative returns, monthly benchmark returns and drawdowns from each running peak are decimals | [Result code](chapters/portfolio-allocation/analysis.R#L909) |
| Table 5.20 | Three policies on the same USD equity-index marks. January 2019–November 2026. Forecast SD is the average annualized estimate at the trade dates. Net growth includes costs | [Result code](chapters/portfolio-allocation/analysis.R#L919) |

## 6. Value at Risk

| Result | Caption | Source |
| --- | --- | --- |
| Table 6.1 | One-session tail estimates for 30 November 2026. Losses in USD thousands on a USD 10 million position | [Result code](chapters/value-at-risk/analysis.R#L959) |
| Table 6.2 | One-session VaR exceedances from May 2019 to November 2026 and in March 2020. Mean excess over the threshold is in USD thousands and uses exceedance days only | [Result code](chapters/value-at-risk/analysis.R#L959) |
| Table 6.3 | One-session VaR thresholds and Expected Shortfall forecasts at the 99 percent level, with realized losses on 12 March 2020. All amounts are in USD thousands on a USD 10 million position | [Result code](chapters/value-at-risk/analysis.R#L959) |
| Table 6.4 | First six observations of local index points and exchange rates. USDGBP is USD per GBP, EURUSD is EUR per USD and YENUSD is JPY per USD | [Result code](chapters/value-at-risk/analysis.R#L7) |
| Table 6.5 | Selected historical index levels expressed in US dollars | [Result code](chapters/value-at-risk/analysis.R#L22) |
| Figure 6.1 | Historical index levels on a USD-equivalent scale. The displayed Nikkei is multiplied by 100 | [Result code](chapters/value-at-risk/analysis.R#L29) |
| Figure 6.2 | Zoomed USD-equivalent index levels. Dots mark the September 26, 2008 observations. The displayed Nikkei is multiplied by 100 | [Result code](chapters/value-at-risk/analysis.R#L56) |
| Table 6.6 | Realized US-dollar index levels on 26 September 2008. The displayed Adj scale retains Nikkei multiplied by 100 | [Result code](chapters/value-at-risk/analysis.R#L95) |
| Table 6.7 | Historical USD-equivalent index levels used to construct the one-day scenarios | [Result code](chapters/value-at-risk/analysis.R#L102) |
| Table 6.8 | Selected one-day scenario index levels in USD-equivalent units | [Result code](chapters/value-at-risk/analysis.R#L117) |
| Figure 6.3 | One-day historical scenarios and realized index levels on September 26, 2008. Levels are USD equivalents with the Nikkei displayed at 100 times its converted level | [Result code](chapters/value-at-risk/analysis.R#L128) |
| Table 6.9 | One-day benchmark scenarios. The S columns are USD-equivalent index levels. Portfolio value p and signed loss l are in USD thousands | [Result code](chapters/value-at-risk/analysis.R#L157) |
| Figure 6.4 | One-day scenario losses for the September 25, 2008 portfolio. Negative losses are gains | [Result code](chapters/value-at-risk/analysis.R#L180) |
| Figure 6.5 | Histogram of one-day portfolio losses between September 25 and 26, 2008. Negative losses are gains | [Result code](chapters/value-at-risk/analysis.R#L209) |
| Figure 6.6 | Density of one-day portfolio losses between September 25 and 26, 2008. Negative losses are gains | [Result code](chapters/value-at-risk/analysis.R#L230) |
| Figure 6.7 | One-day historical portfolio losses between September 25 and 26, 2008, with Hull-style axes | [Result code](chapters/value-at-risk/analysis.R#L254) |
| Table 6.10 | Fifteen largest one-day historical scenario losses (USD thousands) | [Result code](chapters/value-at-risk/analysis.R#L273) |
| Table 6.11 | Six smallest signed one-day historical scenario losses (USD thousands). Negative losses are gains | [Result code](chapters/value-at-risk/analysis.R#L280) |
| Table 6.12 | One-day 99% VaR from the fifth-worst historical loss (thousand USD) | [Result code](chapters/value-at-risk/analysis.R#L290) |
| Figure 6.8 | Historical scenario IDs for the 19 largest one-day losses. The lines mark the fifth-worst loss and the realized next-day loss | [Result code](chapters/value-at-risk/analysis.R#L295) |
| Figure 6.9 | One-day type-7 VaR across confidence levels, with the fifth-worst scenario loss for reference | [Result code](chapters/value-at-risk/analysis.R#L339) |
| Table 6.13 | One-day upper-tail losses and type-7 quantile values (USD thousands). Row labels give quantile levels and scenario number identifies the observation | [Result code](chapters/value-at-risk/analysis.R#L363) |
| Table 6.14 | One-day historical 99% VaR from the fifth-worst loss and the interpolated quantile (USD thousands) | [Result code](chapters/value-at-risk/analysis.R#L377) |
| Table 6.15 | Correlation matrix of daily returns with equal observation weights | [Result code](chapters/value-at-risk/analysis.R#L401) |
| Table 6.16 | Daily return covariance matrix with equal observation weights (squared decimal returns) | [Result code](chapters/value-at-risk/analysis.R#L410) |
| Table 6.17 | EWMA daily return covariance matrix (squared decimal returns) | [Result code](chapters/value-at-risk/analysis.R#L458) |
| Table 6.18 | Daily normal risk for the original allocation. Variance is in squared thousands of dollars. Standard deviation and VaR are in thousands of dollars | [Chapter code](chapters/value-at-risk/analysis.R) |
| Table 6.19 | Daily index volatility (%) under equal observation weights and EWMA | [Result code](chapters/value-at-risk/analysis.R#L500) |
| Table 6.20 | Benchmark index weights as decimal shares of portfolio capital | [Result code](chapters/value-at-risk/analysis.R#L510) |
| Table 6.21 | Benchmark, minimum-variance, CAC 40 target and equal weights as decimal shares of portfolio capital | [Result code](chapters/value-at-risk/analysis.R#L559) |
| Figure 6.10 | Original and minimum-variance allocations in mean-volatility space. Legend weights are decimal shares in DJIA, FTSE 100, CAC 40 and Nikkei 225 order | [Result code](chapters/value-at-risk/analysis.R#L564) |
| Figure 6.11 | Original, minimum-variance and equal-weight allocations. Legend weights are decimal shares in DJIA, FTSE 100, CAC 40 and Nikkei 225 order | [Result code](chapters/value-at-risk/analysis.R#L595) |
| Figure 6.12 | Simulated one-day returns for the minimum-variance allocation. The blue line marks the realized return | [Result code](chapters/value-at-risk/analysis.R#L620) |
| Figure 6.13 | Simulated one-day returns for the original allocation. The blue line marks the realized return | [Result code](chapters/value-at-risk/analysis.R#L637) |
| Figure 6.14 | Simulated one-day returns for the CAC 40 target-return allocation. The blue line marks the realized return | [Result code](chapters/value-at-risk/analysis.R#L654) |
| Figure 6.15 | CAC 40 target-return allocation and benchmark. Legend weights are decimal shares in DJIA, FTSE 100, CAC 40 and Nikkei 225 order | [Result code](chapters/value-at-risk/analysis.R#L671) |
| Table 6.22 | One-day VaR by method and allocation at the 99 percent level (USD thousands). The type-7 estimate applies to the original weights | [Result code](chapters/value-at-risk/analysis.R#L888) |
| Figure 6.16 | Historical one-day gains and losses under original, minimum-variance and CAC 40 target-return weights (USD thousands) | [Result code](chapters/value-at-risk/analysis.R#L893) |
| Figure 6.17 | One-day portfolio loss quantiles under alternative weights. Negative losses are gains | [Result code](chapters/value-at-risk/analysis.R#L942) |

## 7. Blockchain

| Result | Caption | Source |
| --- | --- | --- |
| Table 7.1 | Bitcoin objects and their financial modeling questions | In the book |
| Table 7.2 | Components of the generic ledger model | In the book |
| Table 7.3 | Initial wallet balances in illustrative ledger units | [Result code](chapters/blockchain/analysis.R#L7) |
| Table 7.4 | Alice's requests with the payment to Bob processed first. Required balance is amount plus fee; all amounts are units | [Result code](chapters/blockchain/analysis.R#L27) |
| Table 7.5 | Fields of the first block before hashing. The example timestamp has no time zone | [Result code](chapters/blockchain/analysis.R#L41) |
| Table 7.6 | Block contents, parent-hash links and hashes in the three-block chain. Timestamps are illustrative clock times | [Result code](chapters/blockchain/analysis.R#L119) |
| Table 7.7 | Content and parent-link checks before and after altering block 2 | [Result code](chapters/blockchain/analysis.R#L138) |
| Table 7.8 | First successful nonces and observed and expected hash evaluations by required leading zeros | [Result code](chapters/blockchain/analysis.R#L164) |
| Figure 7.1 | Hash evaluations through the first successful nonce for the same candidate block. The vertical axis is logarithmic | [Result code](chapters/blockchain/analysis.R#L177) |
| Table 7.9 | Payment inclusion by fee rank and block capacity. Amounts and fees per transaction are in ledger units | [Result code](chapters/blockchain/analysis.R#L223) |
| Table 7.10 | Wallet balances in ledger units after processing the selected payments | [Result code](chapters/blockchain/analysis.R#L227) |
| Figure 7.2 | Fee per transaction in ledger units, ranked with its inclusion decision | [Result code](chapters/blockchain/analysis.R#L232) |
| Figure 7.3 | Wallet balances in ledger units before and after the mined block | [Result code](chapters/blockchain/analysis.R#L254) |
| Table 7.11 | Hash comparison before and after changing a payment in the mined block | [Result code](chapters/blockchain/analysis.R#L300) |
| Table 7.12 | Private and public key roles in transaction authorization | [Result code](chapters/blockchain/analysis.R#L319) |
| Table 7.13 | Byte lengths of the serialized transaction, SHA-256 digest and RSA signature | [Result code](chapters/blockchain/analysis.R#L335) |
| Table 7.14 | Verification of the same RSA signature for the original and altered recipients | [Result code](chapters/blockchain/analysis.R#L369) |
| Table 7.15 | RSA encryption and decryption of the payment note | [Result code](chapters/blockchain/analysis.R#L388) |
| Table 7.16 | Cryptographic objects and their financial roles | In the book |
| Table 7.17 | Custody arrangements, signing authority and financial risks | [Result code](chapters/blockchain/analysis.R#L422) |
| Figure 7.4 | A simplified peer-to-peer blockchain network | [Result code](chapters/blockchain/analysis.R#L427) |
| Table 7.18 | Correspondence between the simplified ledger model and Bitcoin | In the book |
| Table 7.19 | Protocol roles and market access roles | In the book |
| Table 7.20 | The operational path of a Bitcoin transaction | In the book |
| Table 7.21 | Inputs, outputs, change and fee in the UTXO example | [Result code](chapters/blockchain/run.R#L9) |
| Figure 7.5 | Synthetic participant and service flows. Edge widths reflect BTC amounts and node sizes reflect total incoming plus outgoing BTC. The fee pool groups fees for display | [Result code](chapters/blockchain/analysis.R#L532) |
| Table 7.22 | Participant-flow totals and degree by node. Degree counts incoming and outgoing links. Flows are BTC | [Result code](chapters/blockchain/analysis.R#L656) |
| Figure 7.6 | Incoming plus outgoing BTC by node in the synthetic participant-flow network | [Result code](chapters/blockchain/analysis.R#L661) |
| Figure 7.7 | Catch-up probability in the idealized block race. The logarithmic vertical axis shows decimal probabilities and the legend gives the attacker's percentage share | [Result code](chapters/blockchain/analysis.R#L687) |
| Table 7.23 | On-chain records and off-chain claims | In the book |
| Figure 7.8 | Tokenization layers from off-chain asset to cash-flow rule | [Result code](chapters/blockchain/analysis.R#L719) |
| Table 7.24 | Token balances by holder before and after the transfers | [Result code](chapters/blockchain/analysis.R#L801) |
| Figure 7.9 | Number of tokens held by each participant before and after transfers | [Result code](chapters/blockchain/analysis.R#L808) |
| Table 7.25 | One-time pool distribution. Token balances are counts, ownership is a fraction of outstanding tokens, and cash flows are in illustrative currency units | [Result code](chapters/blockchain/analysis.R#L835) |
| Table 7.26 | Scenario present values in illustrative currency units for the full pool and per token, using annual decimal discount rates | [Result code](chapters/blockchain/analysis.R#L867) |
| Table 7.27 | Present value of each full token position across scenarios, in illustrative currency units | [Result code](chapters/blockchain/analysis.R#L871) |
| Figure 7.10 | Present value of each holder's entire token balance in illustrative currency units under three cash-flow and discount-rate scenarios | [Result code](chapters/blockchain/analysis.R#L878) |
| Table 7.28 | Address activity counts and transfer amounts in illustrative units. Service label is a 0/1 indicator and score is a unitless index | [Result code](chapters/blockchain/analysis.R#L922) |
| Figure 7.11 | Illustrative unitless exposure score by address, with observed service links distinguished by color | [Result code](chapters/blockchain/analysis.R#L927) |
| Figure 7.12 | Blockchain mechanisms and financial modeling questions | [Result code](chapters/blockchain/analysis.R#L949) |
| Table 7.29 | Optional visual resources and their uses | In the book |

## 9. Building and Evaluating Time Series Forecasts

| Result | Caption | Source |
| --- | --- | --- |
| Table 9.1 | Notation for the monthly forecasting problem. Sales, forecasts and errors are in USD millions | In the book |
| Table 9.2 | R objects and their roles in the forecasting calculation | In the book |
| Table 9.3 | First six monthly observations from FRED | [Chapter code](chapters/time-series-forecasts/analysis.R) |
| Table 9.4 | Final six monthly sales observations | [Chapter code](chapters/time-series-forecasts/analysis.R) |
| Figure 9.1 | Monthly alcoholic-beverage wholesale sales | [Result code](chapters/time-series-forecasts/analysis.R#L14) |
| Figure 9.2 | Zoom: Monthly alcoholic-beverage wholesale sales | [Result code](chapters/time-series-forecasts/analysis.R#L38) |
| Table 9.5 | Reading the components of a time-series decomposition. In the multiplicative decompositions below, sales and trend are in USD millions; seasonal and irregular components are dimensionless ratios | In the book |
| Figure 9.3 | X-11 multiplicative decomposition of monthly wholesale sales. Sales and trend are in USD millions. Seasonal and irregular components are dimensionless ratios. The vertical bars at left indicate scale only. Each panel uses its own vertical scale, so compare movements against the axis of that panel | [Result code](chapters/time-series-forecasts/analysis.R#L67) |
| Table 9.6 | Reconstruction from the final five X-11 rows. Sales, trend, reconstruction, and difference are in USD millions. The two factors are dimensionless | [Result code](chapters/time-series-forecasts/analysis.R#L75) |
| Table 9.7 | Sales and estimated X-11 trend around the 2020 change | [Result code](chapters/time-series-forecasts/analysis.R#L87) |
| Figure 9.4 | Change in the estimated X-11 sales trend between June and July 2020 | [Result code](chapters/time-series-forecasts/analysis.R#L100) |
| Table 9.8 | Observations with X-11 irregular factors below 0.95 | [Result code](chapters/time-series-forecasts/analysis.R#L116) |
| Figure 9.5 | Two negative spikes in the X-11 sales irregular component | [Result code](chapters/time-series-forecasts/analysis.R#L121) |
| Figure 9.6 | SEATS decomposition of monthly wholesale sales. Sales and trend are in USD millions; seasonal and irregular components are dimensionless ratios | [Result code](chapters/time-series-forecasts/analysis.R#L136) |
| Figure 9.7 | Seasonal plot of monthly wholesale sales | [Result code](chapters/time-series-forecasts/analysis.R#L146) |
| Figure 9.8 | Seasonal plot of monthly wholesale sales, 2023--2026. The 2026 path ends in September | [Result code](chapters/time-series-forecasts/analysis.R#L157) |
| Figure 9.9 | Seasonal subseries of monthly wholesale sales | [Result code](chapters/time-series-forecasts/analysis.R#L170) |
| Figure 9.10 | Autocorrelation function of monthly wholesale sales | [Result code](chapters/time-series-forecasts/analysis.R#L179) |
| Table 9.9 | Four transparent forecast rules for monthly sales in USD millions; \(h\) and \(m\) count months | In the book |
| Table 9.10 | Estimated variance for the four simple forecast rules in squared millions of US dollars | [Chapter code](chapters/time-series-forecasts/analysis.R) |
| Table 9.11 | October 2025--September 2026 forecast accuracy: four simple rules | [Result code](chapters/time-series-forecasts/analysis.R#L218) |
| Figure 9.11 | Four simple forecasts of monthly wholesale sales | [Result code](chapters/time-series-forecasts/analysis.R#L230) |
| Figure 9.12 | Four simple forecasts of monthly wholesale sales, enlarged view | [Result code](chapters/time-series-forecasts/analysis.R#L242) |
| Figure 9.13 | Seasonal-naive sales forecast, enlarged evaluation view. MAPE is in percent over October 2025--September 2026 | [Result code](chapters/time-series-forecasts/analysis.R#L257) |
| Table 9.12 | Reading the selected ETS(M,A,M) model | In the book |
| Figure 9.14 | State components of the fitted ETS(M,A,M) model. Sales and level are in USD millions; slope is in USD millions per month. Season is a dimensionless multiplier and remainder is a dimensionless relative innovation | [Result code](chapters/time-series-forecasts/analysis.R#L290) |
| Table 9.13 | ETS reconstruction for horizons 1–12. Projected levels and forecasts are in USD millions. Seasonal multipliers are dimensionless | [Result code](chapters/time-series-forecasts/analysis.R#L321) |
| Table 9.14 | Monthly ETS forecasts for October 2025–September 2026. In N(mean, variance), the mean is in USD millions and the variance is in (USD million) squared | [Result code](chapters/time-series-forecasts/analysis.R#L298) |
| Figure 9.15 | Monthly sales forecast from ETS(M,A,M) | [Result code](chapters/time-series-forecasts/analysis.R#L351) |
| Figure 9.16 | Monthly sales forecast from ETS(M,A,M), enlarged view. MAPE is in percent over October 2025--September 2026 | [Result code](chapters/time-series-forecasts/analysis.R#L361) |
| Table 9.15 | October 2025--September 2026 forecast accuracy after adding ETS | [Chapter code](chapters/time-series-forecasts/analysis.R) |
| Table 9.16 | Non-seasonal ARIMA orders | In the book |
| Figure 9.17 | Conditional means and pointwise 95% prediction intervals for illustrative MA(1) and AR(1) processes with Gaussian innovations | [Result code](chapters/time-series-forecasts/analysis.R#L388) |
| Table 9.17 | Seasonal ARIMA orders for monthly data | In the book |
| Figure 9.18 | ACF and PACF after regular and seasonal differencing of the training sales. Dashed lines are approximate pointwise white-noise guides | [Result code](chapters/time-series-forecasts/analysis.R#L439) |
| Table 9.18 | Training diagnostics for the proposed and automatic ARIMA fits. Each seasonal period is 12 months. Residual correlations use November 2014–September 2025 | [Result code](chapters/time-series-forecasts/analysis.R#L476) |
| Table 9.19 | Reading the selected seasonal ARIMA specification | In the book |
| Figure 9.19 | Residuals from the fitted fpp3 ARIMA(0,1,5)(0,1,1)[12] model. Residual values are in USD millions; autocorrelations are dimensionless, lags are in months, and histogram counts are numbers of observations | [Result code](chapters/time-series-forecasts/analysis.R#L480) |
| Table 9.20 | Monthly ARIMA forecasts for October 2025--September 2026. In N(mean, variance), the mean is in USD millions and the variance is in (USD million) squared | [Result code](chapters/time-series-forecasts/analysis.R#L504) |
| Figure 9.20 | Monthly sales forecast from ARIMA(0,1,5)(0,1,1)[12] | [Result code](chapters/time-series-forecasts/analysis.R#L515) |
| Figure 9.21 | Monthly sales forecast from ARIMA(0,1,5)(0,1,1)[12], enlarged view. MAPE is in percent over October 2025--September 2026 | [Result code](chapters/time-series-forecasts/analysis.R#L525) |
| Table 9.21 | October 2025--September 2026 forecast accuracy after adding ARIMA | [Chapter code](chapters/time-series-forecasts/analysis.R) |
| Table 9.22 | Components of a one-hidden-layer neural network | In the book |
| Table 9.23 | Reading NNAR(10,1,6)[12] | In the book |
| Figure 9.22 | One 11--6--1 network in the NNAR fit. The fit combines predictions from twenty networks with this architecture | [Result code](chapters/time-series-forecasts/analysis.R#L559) |
| Table 9.24 | The four steps of neural-network forecasting | In the book |
| Table 9.25 | Monthly NNAR forecasts for October 2025--September 2026. Point forecasts and predictive draws are in USD millions; sample[5000] denotes 5,000 draws at each horizon | [Result code](chapters/time-series-forecasts/analysis.R#L585) |
| Figure 9.23 | Monthly sales forecast from NNAR(10,1,6)[12] | [Result code](chapters/time-series-forecasts/analysis.R#L608) |
| Figure 9.24 | Monthly sales forecast from NNAR(10,1,6)[12], enlarged view. MAPE is in percent over October 2025--September 2026 | [Result code](chapters/time-series-forecasts/analysis.R#L618) |
| Table 9.26 | Forecast accuracy for all seven rules over October 2025--September 2026 | [Chapter code](chapters/time-series-forecasts/analysis.R) |

## 10. Time Series Forecasting: Validation and Ensembles

| Result | Caption | Source |
| --- | --- | --- |
| Table 10.1 | First six monthly FRED observations (USD millions) | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.2 | Final six monthly sales observations (USD millions) | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.3 | Rows in the supervised forecasting table | In the book |
| Table 10.4 | Samples for the single-block illustration and final test | [Result code](chapters/validation-and-ensembles/analysis.R#L1) |
| Figure 10.1 | Monthly wholesale sales. The validation shading marks the single-block illustration; test shading marks the common test | [Result code](chapters/validation-and-ensembles/analysis.R#L17) |
| Figure 10.2 | Single-block illustration and common test, enlarged view of monthly wholesale sales | [Result code](chapters/validation-and-ensembles/analysis.R#L22) |
| Table 10.5 | Calendar and trend predictors at the forecast origin | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.6 | Calendar and trend predictors at the forecast origin | [Result code](chapters/validation-and-ensembles/analysis.R#L38) |
| Table 10.7 | First six rows of the selected modeling table. Sales are in USD millions; the time index is seconds since 1970-01-01 UTC. Year and month are calendar labels | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.8 | Chronological split for the single-block illustration and the final test | [Result code](chapters/validation-and-ensembles/analysis.R#L1) |
| Table 10.9 | The twelve held-out monthly sales values (USD millions) | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.10 | Neural-network support calculations | In the book |
| Table 10.11 | Linear baseline and tree candidates. Validation ME, RMSE and MAE are in USD millions; MAPE and MPE are percentages | [Result code](chapters/validation-and-ensembles/analysis.R#L137) |
| Table 10.12 | Network selection on the five common starts. All RMSE quantities are in USD millions. SD is the sample standard deviation of the five run RMSEs | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.13 | Annual-origin forecast decisions using completed blocks only. The Months column gives the number of training observations. RMSEs refer to the next twelve months and are in USD millions | [Result code](chapters/validation-and-ensembles/analysis.R#L159) |
| Table 10.14 | Test forecasts | [Result code](chapters/validation-and-ensembles/analysis.R#L206) |
| Figure 10.3 | Supervised monthly forecasts (red) against observed sales (black), all from the September 2025 origin | [Result code](chapters/validation-and-ensembles/analysis.R#L223) |
| Table 10.15 | October 2025–September 2026 test performance: ME, RMSE and MAE are in USD millions; MAPE and MPE are percentages | [Result code](chapters/validation-and-ensembles/analysis.R#L243) |
| Table 10.16 | Seasonal ARIMA order notation | In the book |
| Table 10.17 | Complete monthly ARIMA input, October 2013--September 2025 (USD millions). Dashes mark months outside the fitting window | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.18 | Coefficients of the selected forecast::auto.arima benchmark | [Result code](chapters/validation-and-ensembles/analysis.R#L280) |
| Table 10.19 | ARIMA model description, fit criteria and training accuracy through September 2025. AIC and BIC are information criteria; MASE and lag-1 correlation are dimensionless | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.20 | First ten fitted values and residuals (USD millions); the complete series is in the results package | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Figure 10.4 | Residual diagnostics for the fitted forecast::auto.arima model | [Result code](chapters/validation-and-ensembles/analysis.R#L293) |
| Table 10.21 | ARIMA point forecasts and 80% and 95% prediction limits (USD millions) | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.22 | The twelve forecast rows returned by sw_sweep (USD millions) | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.23 | ARIMA test errors; levels and errors are in USD millions | [Result code](chapters/validation-and-ensembles/analysis.R#L323) |
| Table 10.24 | ARIMA test metrics for October 2025–September 2026. ME, RMSE and MAE are in USD millions; MAPE and MPE are percentages | [Result code](chapters/validation-and-ensembles/helpers.R#L2) |
| Figure 10.5 | Monthly wholesale-sales forecasts from auto.arima, with test observations. Darker and lighter bands are central 80% and 95% prediction intervals. MAPE is in percent over October 2025--September 2026 | [Result code](chapters/validation-and-ensembles/analysis.R#L332) |
| Table 10.25 | Eight eligible methods in the single-block illustration. ME and RMSE are in USD millions; MAPE is in percent | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.26 | Single-block demonstration of combination selection (October 2024–September 2025). ME and RMSE are in USD millions; MAPE is in percent. The complementary search returned no combination | [Chapter code](chapters/validation-and-ensembles/analysis.R) |
| Table 10.27 | Selected equal-weight forecast and realized test errors by month. Amounts are in USD millions | [Result code](chapters/validation-and-ensembles/analysis.R#L372) |
| Figure 10.6 | Validation-selected equal-weight forecast and the twelve test observations. MAPE is in percent over October 2025--September 2026 | [Result code](chapters/validation-and-ensembles/analysis.R#L378) |
| Table 10.28 | Final test comparison on the common twelve months (October 2025–September 2026). ME and RMSE are in USD millions; MAPE is in percent | [Chapter code](chapters/validation-and-ensembles/analysis.R) |

## 11. GARCH Volatility Forecasting

| Result | Caption | Source |
| --- | --- | --- |
| Table 11.1 | S&P 500 closes in index points and simple daily returns in decimals | [Chapter code](chapters/garch-volatility/analysis.R) |
| Figure 11.1 | S&P 500 daily returns | [Result code](chapters/garch-volatility/analysis.R#L17) |
| Table 11.2 | GARCH(1,1) parameters and their interpretation | In the book |
| Table 11.3 | Mathematical notation and R objects in the variance recursion | In the book |
| Table 11.4 | Full maximum likelihood GARCH(1,1) estimates with Gaussian log-likelihood | [Chapter code](chapters/garch-volatility/analysis.R) |
| Table 11.5 | Daily GARCH(1,1) variance and likelihood calculations under full maximum likelihood. Closes are index points, returns are decimals and variances are squared decimal returns | [Chapter code](chapters/garch-volatility/analysis.R) |
| Table 11.6 | Variance targeting GARCH(1,1) estimates with Gaussian log-likelihood | [Chapter code](chapters/garch-volatility/analysis.R) |
| Table 11.7 | Daily GARCH(1,1) variance and likelihood calculations under variance targeting. Closes are index points, returns are decimals and variances are squared decimal returns | [Chapter code](chapters/garch-volatility/analysis.R) |
| Table 11.8 | Daily conditional variances for both GARCH(1,1) estimators. Closes are index points, returns are decimals and variances are squared decimal returns | [Chapter code](chapters/garch-volatility/analysis.R) |
| Figure 11.2 | Variance targeting objective-function contours | [Result code](chapters/garch-volatility/analysis.R#L346) |
| Table 11.9 | Full MLE and variance targeting comparison | [Chapter code](chapters/garch-volatility/analysis.R) |
| Table 11.10 | Optimization and likelihood audit | [Chapter code](chapters/garch-volatility/analysis.R) |
| Table 11.11 | AIC and BIC under two parameter counts for variance targeting | [Chapter code](chapters/garch-volatility/analysis.R) |
| Table 11.12 | Daily conditional variance and volatility from variance targeting. Returns are shocks under the zero-mean model. Returns and volatility are decimals, and variance is in squared decimal-return units | [Chapter code](chapters/garch-volatility/analysis.R) |
| Figure 11.3 | S&P 500 conditional daily volatility from GARCH(1,1) estimated by variance targeting | [Result code](chapters/garch-volatility/analysis.R#L481) |
| Table 11.13 | Day-specific variance and volatility forecasts through 20 trading days under variance targeting. Variance uses squared decimal returns and volatility uses decimal returns | [Chapter code](chapters/garch-volatility/analysis.R) |
| Figure 11.4 | Historical GARCH volatility and its twenty-trading-day forecast from variance targeting: full history and an enlarged view from January 2020. Shading shows a pointwise 95% simulated interval for future conditional volatility | [Result code](chapters/garch-volatility/analysis.R#L520) |
| Table 11.14 | Ljung-Box diagnostics at 20 lags for both GARCH estimators (approximate p-values) | [Result code](chapters/garch-volatility/analysis.R#L624) |
| Figure 11.5 | Autocorrelations of standardized residuals and their squares for both estimators. Dashed lines are approximate pointwise white-noise reference limits | [Result code](chapters/garch-volatility/analysis.R#L644) |
| Table 11.15 | Chronological separation of training and test returns | [Chapter code](chapters/garch-volatility/analysis.R) |
| Figure 11.6 | Fixed-origin GARCH volatility forecasts and daily updated conditional volatilities during the test period. Both paths are shown as daily percentages, as in Section~sec-garch-forecast. Parameters remain fixed at their training estimates | [Result code](chapters/garch-volatility/analysis.R#L722) |
| Figure 11.7 | Three forecasting policies compared with observed squared returns. Columns distinguish the policies; rows distinguish full MLE and variance targeting. All panels use the same test dates and variance scale | [Result code](chapters/garch-volatility/analysis.R#L761) |
| Table 11.16 | Forecast losses across the same 20 daily test dates for all estimators and policies. QLIKE uses decimal variances and scaled MSE is in percentage points to the fourth power | [Chapter code](chapters/garch-volatility/analysis.R) |
| Table 11.17 | Exposure limits for 2020-08-06 under a USD 10,000 daily standard-deviation budget: variance targeting | [Result code](chapters/garch-volatility/analysis.R#L811) |
| Table 11.18 | One-day S&P 500 variance forecasts from August 2020 through November 2026. Average QLIKE uses squared close-to-close returns; lower is better within a row | [Result code](chapters/garch-volatility/analysis.R#L836) |

## 12. Time-Series Evidence on Linear Factor Models

| Result | Caption | Source |
| --- | --- | --- |
| Table 12.1 | Vocabulary for the asset-pricing workflow | In the book |
| Table 12.2 | Economic questions, mathematical objects and code objects | In the book |
| Table 12.3 | Version and provenance of the downloaded Fama-French files | [Result code](chapters/linear-factor-models/analysis.R#L108) |
| Table 12.4 | Selected monthly returns used to identify the CRSP data vintage. Differences are in percentage points | [Result code](chapters/linear-factor-models/analysis.R#L121) |
| Table 12.5 | Sample windows of the downloaded Fama-French data files | [Result code](chapters/linear-factor-models/analysis.R#L136) |
| Table 12.6 | First and last monthly FF3, momentum and risk-free returns (decimals) | [Result code](chapters/linear-factor-models/analysis.R#L144) |
| Table 12.7 | First and last monthly FF5 and risk-free returns (decimals) | [Result code](chapters/linear-factor-models/analysis.R#L152) |
| Table 12.8 | First and last monthly raw returns of the four corner portfolios (decimals) | [Result code](chapters/linear-factor-models/analysis.R#L161) |
| Table 12.9 | Construction and labels of the factor portfolios | In the book |
| Table 12.10 | Annualized performance of the three Fama-French factors and momentum | [Result code](chapters/linear-factor-models/analysis.R#L173) |
| Figure 12.1 | Compounded monthly growth indices for the three Fama-French factors and the risk-free series | [Result code](chapters/linear-factor-models/analysis.R#L179) |
| Figure 12.2 | Distribution of monthly returns for the Fama-French three factors | [Result code](chapters/linear-factor-models/analysis.R#L198) |
| Figure 12.3 | Risk-return profile of the factor portfolios | [Result code](chapters/linear-factor-models/analysis.R#L215) |
| Figure 12.4 | Compounded monthly growth indices for Fama-French factors and momentum | [Result code](chapters/linear-factor-models/analysis.R#L240) |
| Figure 12.5 | Distribution of monthly factor returns | [Result code](chapters/linear-factor-models/analysis.R#L259) |
| Table 12.11 | Annualized performance of the Fama-French five factors | [Result code](chapters/linear-factor-models/analysis.R#L281) |
| Table 12.12 | Annualized performance of the combined factor set | [Result code](chapters/linear-factor-models/analysis.R#L295) |
| Figure 12.6 | Risk-return profile of the Fama-French five factors | [Result code](chapters/linear-factor-models/analysis.R#L301) |
| Figure 12.7 | Risk-return profile of all factors used in the chapter | [Result code](chapters/linear-factor-models/analysis.R#L326) |
| Figure 12.8 | Compounded monthly growth indices for the five Fama-French factors | [Result code](chapters/linear-factor-models/analysis.R#L351) |
| Figure 12.9 | Compounded monthly growth indices for the combined factor set | [Result code](chapters/linear-factor-models/analysis.R#L370) |
| Figure 12.10 | Distribution of monthly returns for the Fama-French five factors | [Result code](chapters/linear-factor-models/analysis.R#L389) |
| Figure 12.11 | Distribution of monthly returns for all factors used in the chapter | [Result code](chapters/linear-factor-models/analysis.R#L406) |
| Table 12.13 | FCNTX raw and excess returns joined to factor returns. All returns are monthly decimals | [Result code](chapters/linear-factor-models/analysis.R#L534) |
| Table 12.14 | Estimation samples used by the asset-pricing models | [Result code](chapters/linear-factor-models/analysis.R#L544) |
| Table 12.15 | Provenance of the downloaded FCNTX price series | [Result code](chapters/linear-factor-models/analysis.R#L562) |
| Table 12.16 | First and last daily FCNTX adjusted closing prices (USD per fund share) | [Result code](chapters/linear-factor-models/analysis.R#L578) |
| Table 12.17 | First and last FCNTX monthly raw returns (decimals) | [Result code](chapters/linear-factor-models/analysis.R#L586) |
| Table 12.18 | First and last FCNTX excess returns joined to all factors. Records are columns; dates and identifiers are retained in the first rows. Returns and factors are decimals | [Result code](chapters/linear-factor-models/analysis.R#L595) |
| Table 12.19 | First and last portfolio observations joined to FF3 and momentum. Raw, excess and factor returns are monthly decimals | [Result code](chapters/linear-factor-models/analysis.R#L604) |
| Table 12.20 | First and last 25-portfolio excess-return rows joined to the expanded factor set. Records are columns; dates and identifiers are retained in the first rows. Returns and factors are decimals | [Result code](chapters/linear-factor-models/analysis.R#L613) |
| Table 12.21 | Annualized performance of FCNTX excess returns and the factors | [Result code](chapters/linear-factor-models/analysis.R#L632) |
| Figure 12.12 | Risk-return profile of FCNTX excess returns and the factors | [Result code](chapters/linear-factor-models/analysis.R#L638) |
| Figure 12.13 | Compounded indices using FCNTX monthly excess returns and the factor returns | [Result code](chapters/linear-factor-models/analysis.R#L663) |
| Figure 12.14 | Compounded indices from the monthly excess returns of FCNTX and the market | [Result code](chapters/linear-factor-models/analysis.R#L681) |
| Figure 12.15 | Distribution of monthly excess returns for FCNTX and the market factor | [Result code](chapters/linear-factor-models/analysis.R#L700) |
| Table 12.22 | Lowest and highest return-risk ratios among the 25 size-value portfolios | [Result code](chapters/linear-factor-models/analysis.R#L734) |
| Figure 12.16 | Risk-return profile of the 25 size-value portfolios | [Result code](chapters/linear-factor-models/analysis.R#L740) |
| Figure 12.17 | Compounded growth indices from monthly raw returns for the four corner size-value portfolios | [Result code](chapters/linear-factor-models/analysis.R#L762) |
| Table 12.23 | Mean monthly raw returns for the size-value surface (percent) | [Result code](chapters/linear-factor-models/analysis.R#L813) |
| Figure 12.18 | Average monthly raw returns (percent) for the 25 size-value portfolios. Height and color represent the return, and the horizontal grid indexes size and book-to-market quintiles | [Result code](chapters/linear-factor-models/analysis.R#L820) |
| Table 12.24 | CAPM time-series regression for FCNTX. The intercept and its standard error use monthly decimal returns. Beta and its standard error are dimensionless | [Result code](chapters/linear-factor-models/analysis.R#L834) |
| Figure 12.19 | FCNTX excess returns and CAPM fitted values | [Result code](chapters/linear-factor-models/analysis.R#L840) |
| Figure 12.20 | Observed and fitted monthly FCNTX excess returns | [Result code](chapters/linear-factor-models/analysis.R#L854) |
| Figure 12.21 | FCNTX monthly residuals against fitted excess returns | [Result code](chapters/linear-factor-models/analysis.R#L871) |
| Figure 12.22 | FCNTX monthly CAPM residuals through time | [Result code](chapters/linear-factor-models/analysis.R#L886) |
| Figure 12.23 | Autocorrelation function for FCNTX CAPM residuals | [Result code](chapters/linear-factor-models/analysis.R#L899) |
| Table 12.25 | Breusch-Godfrey residual test for the FCNTX CAPM regression through 10 monthly lags | [Result code](chapters/linear-factor-models/analysis.R#L929) |
| Table 12.26 | Lowest and highest CAPM market betas among the 25 portfolios | [Result code](chapters/linear-factor-models/analysis.R#L943) |
| Table 12.27 | Small-growth and small-value portfolios under the CAPM, January 1927–December 2020. Means and fitted returns are monthly percentages; alphas are percentage points | [Result code](chapters/linear-factor-models/analysis.R#L1852) |
| Table 12.28 | Time-series regressions and the CAPM | [Result code](chapters/linear-factor-models/analysis.R#L953) |
| Table 12.29 | Lowest and highest CAPM goodness-of-fit values among the 25 portfolios. R-squared values are proportions and sigma is the residual standard deviation in monthly decimal returns | [Result code](chapters/linear-factor-models/analysis.R#L967) |
| Table 12.30 | Lowest and highest Breusch-Godfrey p-values through 10 monthly lags for the 25 CAPM residual series | [Result code](chapters/linear-factor-models/analysis.R#L979) |
| Figure 12.24 | FF3 conditional market beta and average monthly excess returns for the 25 portfolios | [Result code](chapters/linear-factor-models/analysis.R#L1029) |
| Figure 12.25 | FF3 conditional market beta and average monthly excess returns grouped by size | [Result code](chapters/linear-factor-models/analysis.R#L1044) |
| Figure 12.26 | FF3 conditional market beta and average monthly excess returns grouped by book-to-market | [Result code](chapters/linear-factor-models/analysis.R#L1062) |
| Figure 12.27 | FF3 sample-mean check for monthly excess returns with the intercept included (%) | [Result code](chapters/linear-factor-models/analysis.R#L1080) |
| Table 12.31 | Roadmap for the FF3 benchmark and the comparison models | [Result code](chapters/linear-factor-models/analysis.R#L1194) |
| Table 12.32 | Time-series fits for two of the 25 portfolios. Alphas are monthly percentage points. FF3 long uses January 1927–December 2020. Both common fits use July 1963–December 2020 | [Result code](chapters/linear-factor-models/analysis.R#L1200) |

## 13. Cross-Sectional Tests of Linear Factor Models

| Result | Caption | Source |
| --- | --- | --- |
| Table 13.1 | Two rows from the FF3 cross-section. Returns are monthly means (%) | [Chapter code](chapters/linear-factor-models/analysis.R) |
| Table 13.2 | Time-series and cross-sectional estimation layers | In the book |
| Table 13.3 | Estimating prices of risk from portfolio betas | [Result code](chapters/linear-factor-models/analysis.R#L1323) |
| Table 13.4 | Cross-sectional regression on estimated betas. The intercept and prices of risk use monthly percentage returns. Standard errors are monthly percentage points | [Result code](chapters/linear-factor-models/analysis.R#L1331) |
| Table 13.5 | Beta-method cross-sectional fit. Residual sigma uses monthly percentage points, deviance uses their square and R-squared values are proportions | [Result code](chapters/linear-factor-models/analysis.R#L1339) |
| Table 13.6 | FF3 prices under three restrictions on the same 25 portfolios. Entries are monthly percentages; the traded-factor column fixes the intercept at zero and uses observed factor means | [Result code](chapters/linear-factor-models/analysis.R#L1855) |
| Table 13.7 | Average-return errors under the three FF3 pricing rules. RMSE and maximum absolute error are monthly percentage points; every R-squared uses the same centered total sum of squares | [Result code](chapters/linear-factor-models/analysis.R#L1855) |
| Table 13.8 | Contributions to SMALL LoBM's fitted monthly mean under the three FF3 rules, in percentage points. Sum each column to obtain its fitted mean | [Result code](chapters/linear-factor-models/analysis.R#L1857) |
| Table 13.9 | Small-stock corner portfolios under the common-sample FF3 comparison. Means and fits are monthly percentages; alpha is the observed mean minus the traded-factor fit, in percentage points | [Result code](chapters/linear-factor-models/analysis.R#L1857) |
| Table 13.10 | Precision of the unchanged free-intercept two-pass estimates. Estimates are monthly percentages; both standard-error columns are percentage points. Joint HAC uses six Bartlett lags and propagates estimated-beta uncertainty | [Result code](chapters/linear-factor-models/analysis.R#L1861) |
| Figure 13.1 | Observed and fitted mean monthly excess returns from the beta-method cross-section | [Result code](chapters/linear-factor-models/analysis.R#L1345) |
| Table 13.11 | Estimating prices of risk from portfolio betas | [Result code](chapters/linear-factor-models/analysis.R#L1373) |
| Table 13.12 | Data, estimation and interpretation in beta pricing | In the book |
| Table 13.13 | From the pricing condition to SDF-GMM tests | In the book |
| Table 13.14 | SDF notation mapped to the numerical code | In the book |
| Table 13.15 | Estimating a stochastic discount factor by GMM | [Result code](chapters/linear-factor-models/analysis.R#L1399) |
| Table 13.16 | FF3 first-stage SDF loadings and standard errors with identity weighting. Factor inputs are monthly decimal returns | [Result code](chapters/linear-factor-models/analysis.R#L1407) |
| Table 13.17 | FF3 first-stage moment errors in monthly percentage points. The identity criterion is the sum of squared decimal moment errors times the sample size | [Result code](chapters/linear-factor-models/analysis.R#L1415) |
| Table 13.18 | How to read the first-stage GMM tables | In the book |
| Table 13.19 | First-stage FF3 SDF loadings and their implied beta prices on the common sample. Factor means, Sigma times b, and lambda are shown in monthly percentage units; b uses decimal factor inputs | [Result code](chapters/linear-factor-models/analysis.R#L1865) |
| Table 13.20 | FF3 second-stage SDF loadings and standard errors with covariance weighting. Factor inputs are monthly decimal returns | [Result code](chapters/linear-factor-models/analysis.R#L1426) |
| Table 13.21 | FF3 second-stage moment errors in monthly percentage points. The HAC criterion is a dimensionless weighted quadratic | [Result code](chapters/linear-factor-models/analysis.R#L1434) |
| Table 13.22 | Hypothetical correlated-error illustration with a common fixed covariance matrix. Errors and RMSE are percentage points; Q is g-prime S-inverse g, without a sample-size multiplier | [Result code](chapters/linear-factor-models/analysis.R#L1869) |
| Table 13.23 | FF3 SDF-GMM overidentifying-restrictions tests. The identity criterion uses squared decimal moment errors. The HAC criterion and J are dimensionless. First-stage J-statistics and p-values are not reported; the HAC criterion is diagnostic. Formal J-test inference uses the second stage | [Result code](chapters/linear-factor-models/analysis.R#L1446) |
| Figure 13.2 | First-stage SDF-GMM moment fit. Observed mean monthly excess returns and monthly Db components use percentage units | [Result code](chapters/linear-factor-models/analysis.R#L1452) |
| Table 13.24 | Estimating a stochastic discount factor by GMM | [Result code](chapters/linear-factor-models/analysis.R#L1478) |
| Table 13.25 | SDF-GMM tests across FF3, FF3 plus momentum, and FF5. The identity criterion uses squared decimal moment errors. The HAC criterion and J are dimensionless. First-stage J-statistics and p-values are not reported; the HAC criterion is diagnostic. Formal J-test inference uses the second stage. Columns I and II identify first-stage and second-stage GMM; the weight matrices are shown in the first row. FF3+Mom adds momentum | [Result code](chapters/linear-factor-models/analysis.R#L1564) |
| Table 13.26 | Estimating a stochastic discount factor by GMM | [Result code](chapters/linear-factor-models/analysis.R#L1581) |
| Table 13.27 | Checks against adopted CRSP 202607 HAC results (native FF5). J is dimensionless and RMSE is in monthly percentage points | [Result code](chapters/linear-factor-models/analysis.R#L1589) |
| Table 13.28 | Momentum restriction using the same 25 assets, 1,128 months, and four-factor HAC weight matrix in both fits. Criteria include T; RMSE describes the unscaled pricing-moment errors in monthly percentage points | [Result code](chapters/linear-factor-models/analysis.R#L1873) |
| Table 13.29 | FF3 average-return and SDF pricing-moment error statistics in monthly percentage points | [Result code](chapters/linear-factor-models/analysis.R#L1642) |
| Table 13.30 | Pricing errors across methods and portfolios | [Result code](chapters/linear-factor-models/analysis.R#L1670) |
| Figure 13.3 | FF3 fits on the monthly percentage scale. Beta fitted mean returns and SDF Db components are shown against observed mean excess returns. All panels share the same axis ranges; the dashed line marks equality | [Result code](chapters/linear-factor-models/analysis.R#L1676) |
| Figure 13.4 | Beta average-return errors and SDF pricing-moment errors by FF3 test portfolio (monthly percentage points) | [Result code](chapters/linear-factor-models/analysis.R#L1704) |
| Table 13.31 | FF3 errors in mean excess returns for the 25 portfolios and fitted SMALL HiBM minus SMALL LoBM spread (monthly percentage points). January 1927 through December 2020 | [Result code](chapters/linear-factor-models/analysis.R#L1876) |
| Table 13.32 | Largest errors by absolute magnitude in monthly percentage points for the Beta return and SDF moment fits | [Result code](chapters/linear-factor-models/analysis.R#L1751) |
| Figure 13.5 | Beta average-return errors and SDF pricing-moment errors across the size-value grid (monthly percentage points) | [Result code](chapters/linear-factor-models/analysis.R#L1757) |
| Table 13.33 | FF3 pricing errors for 12 value-weighted industries and RMSE by portfolio set (monthly percentage points). All prices and SDF loadings were estimated on the 25 size–value portfolios. Both sets use July 1963–December 2020 | [Result code](chapters/linear-factor-models/analysis.R#L1796) |
| Table 13.34 | Implementation checks for factor-model estimation | In the book |
| Table 13.35 | Econometric questions and their empirical counterparts | In the book |
| Table 13.36 | Econometric limits of the implemented workflow | In the book |

## 14. Financial Management: Investment, Incentives, and Control

| Result | Caption | Source |
| --- | --- | --- |
| Table 14.1 | Friday's cash budget if the order is accepted (USD). The gap is measured before borrowing. The customer pays 60 days after delivery | [Result code](chapters/financial-management/analysis.R#L248) |
| Figure 14.1 | Contribution from the second store under plan A. A transferred block earns the same margin at either location | [Result code](chapters/financial-management/figures.R#L90) |
| Table 14.2 | Alder's two proposals for the same location. Order volumes are in blocks. Operating cash and surplus after the opening cost are incremental US dollars at the common comparison date | [Result code](chapters/financial-management/analysis.R#L30) |
| Table 14.3 | Alder's operating comparison at 16 gross blocks. Only the number of transferred blocks changes. Cash amounts are in US dollars at the common comparison date | [Result code](chapters/financial-management/analysis.R#L168) |
| Table 14.4 | One debt promise in two states. Amounts in US dollars at maturity. The unpaid balance is the shortfall on the promise | [Result code](chapters/financial-management/analysis.R#L314) |
| Figure 14.2 | Dividing the assets at maturity. The creditor receives up to $80. The shareholders receive each dollar above that amount | [Result code](chapters/financial-management/figures.R#L54) |
| Table 14.5 | One production slot and two bonus agreements. Contribution before the bonus, the manager's bonus and the owners' remaining cash are in dollars on Friday | [Result code](chapters/financial-management/analysis.R#L263) |
| Table 14.6 | Expected dollars at debt maturity under each policy. These amounts average the state payments using the stipulated probabilities | [Result code](chapters/financial-management/analysis.R#L58) |
| Figure 14.3 | Changes relative to leaving the job unfinished when shareholders alone supply the cash. All amounts are in US dollars on the settlement date | [Result code](chapters/financial-management/figures.R#L128) |
| Figure 14.4 | Financing completion with a binding contribution. The creditor moves first. Each terminal pair gives net payoffs to shareholders and the creditor, in that order, in settlement-date dollars | [Result code](chapters/financial-management/figures.R#L1) |
| Table 14.7 | Shareholders' responses to five illustrative offers. Each pair lists the net payments to shareholders and the creditor in that order, in US dollars at the common comparison date. The response assumes the offer was made and that shareholders accept at indifference | [Result code](chapters/financial-management/analysis.R#L206) |
| Table 14.8 | Can the parties finance completion on terms both can accept? The cost is $30. The last two columns refer to the lender's contribution. All amounts are in US dollars on the settlement date | [Result code](chapters/financial-management/analysis.R#L281) |

## 15. Valuing Cash Flows for Financial Decisions

| Result | Caption | Source |
| --- | --- | --- |
| Table 15.1 | The investment offer and its 5% alternative on the two comparison dates | [Result code](chapters/valuing-cash-flows/run.R#L178) |
| Table 15.2 | The loan offer and its 5% alternative on the two comparison dates | [Result code](chapters/valuing-cash-flows/run.R#L178) |
| Table 15.3 | Two uses of the same $97 today under the revised offer (USD). Year 2 amounts are measured at year-end | [Result code](chapters/valuing-cash-flows/analysis.R#L1) |
| Table 15.4 | Repayment at maturity by loan term and fee (USD). Both lenders deliver $100 net today in each scenario | [Result code](chapters/valuing-cash-flows/analysis.R#L49) |
| Table 15.5 | Selected years of the retirement account (USD). Deposits arrive at year-end | [Result code](chapters/valuing-cash-flows/analysis.R#L64) |
| Figure 15.1 | Each dot marks a deposit. All three balances are measured on the same date, shown by the vertical line at year 20 | [Result code](chapters/valuing-cash-flows/figures.R#L97) |
| Table 15.6 | Three deposit schedules for $1,000,000 at the end of year 20 | [Result code](chapters/valuing-cash-flows/analysis.R#L87) |
| Table 15.7 | Selected months of the car loan (USD). Principal is the amount repaid that month | [Result code](chapters/valuing-cash-flows/analysis.R#L118) |
| Figure 15.2 | The 36 car payments and the balance each leaves outstanding. Month zero shows the amount borrowed before any payment | [Result code](chapters/valuing-cash-flows/figures.R#L127) |
| Table 15.8 | Contractual and accelerated car loan schedules. Amounts are in USD and sum payments on their scheduled dates without discounting | [Result code](chapters/valuing-cash-flows/analysis.R#L146) |
| Table 15.9 | Two ways to repay the same USD 300,000 in 36 months at 1% per month. The last column totals interest over the life of the loan. Amounts in USD | [Result code](chapters/valuing-cash-flows/analysis.R#L223) |
| Table 15.10 | Four quarterly payments on the loan (USD). All four payments come from the same unrounded installment | [Result code](chapters/valuing-cash-flows/analysis.R#L246) |
| Figure 15.3 | The bond buyer pays the price on December 31, 2025, just after a coupon. The last receipt includes principal. Arrow lengths are schematic | [Result code](chapters/valuing-cash-flows/figures.R#L1) |
| Figure 15.4 | Price of the promised bond cash flows as a function of effective annual yield. The marked point reproduces the hypothetical quotation | [Result code](chapters/valuing-cash-flows/figures.R#L26) |
| Figure 15.5 | Effective annual spot rates by maturity for the bond comparison. Each point gives a rate for one dated payment | [Result code](chapters/valuing-cash-flows/figures.R#L43) |
| Table 15.11 | Bond value and purchase margin under parallel and individual maturity changes. The settlement outlay is $97.90. Values are USD per $100 of face value | [Result code](chapters/valuing-cash-flows/analysis.R#L406) |
| Table 15.12 | Present value by payment date before and after a 25-basis-point rise. Values are USD per $100 of face value | [Result code](chapters/valuing-cash-flows/analysis.R#L396) |
| Table 15.13 | Payments at one year and present values for the state-contingent contracts (USD) | [Result code](chapters/valuing-cash-flows/analysis.R#L445) |
| Table 15.14 | Payments available for distribution in one year and their value today (USD). Each state has probability one-half | [Result code](chapters/valuing-cash-flows/analysis.R#L835) |
| Table 15.15 | An independent valuation and two conditions compatible with the $78 quote. Recovery is paid in one year. The middle row uses the unrounded recovery threshold | [Result code](chapters/valuing-cash-flows/analysis.R#L455) |
| Table 15.16 | Cash flows for keeping or replacing the machine and discounted incremental cash flow (USD). Negative values are outflows | [Result code](chapters/valuing-cash-flows/analysis.R#L477) |
| Table 15.17 | Two mutually exclusive improvements. The difference is replacement less retrofit. Outlays today are positive costs. NPVs are gains relative to the alternative in each comparison. Amounts in USD | [Result code](chapters/valuing-cash-flows/analysis.R#L496) |
| Table 15.18 | Replacement under alternative operating assumptions. Gross savings are a share of the base projections. Amounts are USD. Installation costs $80,000 in every row | [Result code](chapters/valuing-cash-flows/analysis.R#L522) |
| Table 15.19 | Replacement with lower gross savings and higher maintenance. Costs and net present values are in USD | [Result code](chapters/valuing-cash-flows/analysis.R#L538) |
| Figure 15.6 | Break-even operating conditions for replacement at an installation price of USD 80,000. Filled points show the four operating scenarios. The open point shows the required savings at USD 2,000 of annual maintenance | [Result code](chapters/valuing-cash-flows/figures.R#L61) |
| Table 15.20 | Annual operations with the old and new machines, in USD. The old machine column applies to each of the four years. Costs and deductions are shown as positive amounts | [Result code](chapters/valuing-cash-flows/analysis.R#L576) |
| Table 15.21 | Cash under each equipment decision after tax, including equipment sales and the investment in spare parts, in USD. The final column discounts replacement less continued use at 10% to today | [Result code](chapters/valuing-cash-flows/analysis.R#L576) |
| Figure 15.7 | The first three distributions are valued individually. The arrows below the timeline trace the value of the later distributions back to today | [Result code](chapters/valuing-cash-flows/figures.R#L166) |
| Table 15.22 | Required and projected continuation values on the same two dates | [Result code](chapters/valuing-cash-flows/analysis.R#L677) |
| Table 15.23 | Total value today (USD) under alternative annual discount and growth rates. Explicit year-end flows and first year after the forecast are fixed. Compare with the illustrative asking price of $175 | [Result code](chapters/valuing-cash-flows/analysis.R#L681) |
| Table 15.24 | Value and margin at a $175 asking price before costs. Monetary amounts are in USD. The required return is 8% | [Result code](chapters/valuing-cash-flows/analysis.R#L708) |

## 16. Capital Structure and the Cost of Financing

| Result | Caption | Source |
| --- | --- | --- |
| Table 16.1 | Book equity, market equity and debt proxy. Monetary amounts are USD billions | [Result code](chapters/capital-structure/model.R#L244) |
| Figure 16.1 | Walmart short-term borrowing and the first five reported fiscal-year buckets of long-term debt maturities, as disclosed at January 31, 2026 | [Result code](chapters/capital-structure/figures.R#L1) |
| Table 16.2 | One-year asset and equity outcomes under two financing plans. Debt, equity and payoffs use illustrative monetary units; returns are one-year percentages | [Result code](chapters/capital-structure/model.R#L2) |
| Table 16.3 | Home Depot yields from the public offering price and issuer proceeds. Initial cash amounts are USD per 100 USD face value. Nominal annual yields compound semiannually; effective yields are annual | [Result code](chapters/capital-structure/model.R#L228) |
| Table 16.4 | The same operating forecast discounted at two rates. PV and NPV are in USD millions today. The first row illustrates a valuation error | [Result code](chapters/capital-structure/model.R#L56) |
| Figure 16.2 | Microsoft equity beta and the central 95% of its scaled Student t reference using the HC3 standard error. The solid line marks the estimate and dashed lines mark the interval endpoints | [Result code](chapters/capital-structure/figures.R#L12) |
| Table 16.5 | Equity betas from five and three years of monthly returns ending in March 2026. The 95% HC3 interval uses the five-year sample | [Result code](chapters/capital-structure/model.R#L259) |
| Figure 16.3 | Equity beta and approximate 95% HC3 intervals by company and sampling window | [Result code](chapters/capital-structure/figures.R#L34) |
| Table 16.6 | Microsoft equity cost and WACC conditional on its equity beta. Rates are annual | [Result code](chapters/capital-structure/beta.R#L229) |
| Table 16.7 | Value and financing rates with fully deductible interest on permanent debt. Debt and firm value use illustrative monetary units; equity cost, WACC and cash-flow-to-value yield are annual percentages | [Result code](chapters/capital-structure/model.R#L83) |
| Table 16.8 | Ten-year investment under the Microsoft beta estimates and a separate sector proxy. WACC is annual effective. Present value and NPV are USD millions today. Break-even cash is in USD millions per year | [Result code](chapters/capital-structure/model.R#L77) |
| Table 16.9 | Three-year operating cash and taxable income assumptions. Amounts are USD millions | [Result code](chapters/capital-structure/model.R#L99) |
| Table 16.10 | Financing the revised investment. Cash is measured at the end of year three. Coupons are annual rates and amounts are USD millions | [Result code](chapters/capital-structure/model.R#L99) |
| Figure 16.4 | Corporate cash under stress, in USD millions. At the end of year 3, the open marker shows cash after interest and its tax saving but before principal. The filled marker shows cash immediately after principal. Dotted segments connect budget dates | [Result code](chapters/capital-structure/model.R#L99) |
| Table 16.11 | Cash under stress as the firm repays 100 at the end of year 3 (USD millions). The firm requires a balance of at least 15 throughout settlement | [Result code](chapters/capital-structure/model.R#L327) |
| Table 16.12 | Two complete budget histories, in USD millions. Cash left at year 3 is available to the original lender after paying the new lender | [Result code](chapters/capital-structure/model.R#L158) |
| Figure 16.5 | Cash available to the two lenders at year 3 under stress, in USD millions. Only the order of payment changes | [Result code](chapters/capital-structure/figures.R#L94) |

## 17. Business Valuation and Acquisition Decisions

| Result | Caption | Source |
| --- | --- | --- |
| Table 17.1 | Selected O'Reilly fiscal-year results. Amounts are USD millions except the margin | [Chapter code](chapters/business-valuation/analysis.R) |
| Table 17.2 | Dates of the evidence available by the March 4 market close | [Result code](chapters/business-valuation/analysis.R#L8) |
| Table 17.3 | Partial adjustment to book equity using two disclosed values. Amounts are USD millions | [Result code](chapters/business-valuation/analysis.R#L16) |
| Table 17.4 | Selected years of the central full-fiscal-year cash flow. Monetary amounts are USD millions | [Chapter code](chapters/business-valuation/analysis.R) |
| Figure 17.1 | Operating profit after tax and cash left after reinvestment in the central projection | [Result code](chapters/business-valuation/figures.R#L1) |
| Table 17.5 | Central risk and financing inputs for the operating discount rate. Rates are annual percentages, betas are dimensionless, and the debt weight is a percentage of financing value | [Chapter code](chapters/business-valuation/analysis.R) |
| Table 17.6 | Central DCF from dated operating cash flows to common equity. Amounts are USD millions | [Result code](chapters/business-valuation/analysis.R#L40) |
| Figure 17.2 | O'Reilly's stand-alone value. The operating value and common equity bars show the totals before and after the adjustments for cash and funded debt | [Result code](chapters/business-valuation/figures.R#L150) |
| Table 17.7 | Assumptions for each case. Sales are in USD millions. Year-five growth is annual. The last three columns give the mature EBIT margin, working capital relative to sales and the return on incremental capital | [Result code](chapters/business-valuation/analysis.R#L46) |
| Table 17.8 | Values under the three scenarios. EV and equity are in USD millions. WACC and perpetual growth are annual rates. Terminal share measures the contribution of continuation to EV today | [Result code](chapters/business-valuation/analysis.R#L49) |
| Figure 17.3 | Central-case value in USD per share under alternative annual discount rates and annual nominal terminal growth rates | [Result code](chapters/business-valuation/figures.R#L25) |
| Table 17.9 | Annual year-five growth and mature margin combinations consistent with the same observed share quote under the other central assumptions | [Result code](chapters/business-valuation/analysis.R#L55) |
| Table 17.10 | Trading comparisons at March 4, 2026. Monetary amounts are USD millions; EV/EBIT and EV/EBITDA are multiples (x). Flows cover O'Reilly's FY2025, AutoZone's 52 weeks ended February 14, 2026, and Advance's 53 weeks ended January 3, 2026 | [Chapter code](chapters/business-valuation/analysis.R) |
| Table 17.11 | O'Reilly values implied by transferring AutoZone's trading multiples. Total amounts are USD millions | [Result code](chapters/business-valuation/analysis.R#L62) |
| Table 17.12 | Historical control transactions. Worldpac's USD 1,500 million is an announced cash price. Uni-Select's CAD 2,800 million is announced enterprise value. Only Worldpac has a matched EBITDA figure here | [Chapter code](chapters/business-valuation/analysis.R) |
| Table 17.13 | Acquisition cash flows at each year end after the assumed closing and their present values at closing, in USD millions. Savings are taxable and integration costs deductible. Net savings and net integration costs are after tax | [Result code](chapters/business-valuation/analysis.R#L78) |
| Table 17.14 | Illustrative acquisition economics on the same stand-alone value. Total amounts are USD millions. The last two columns show the modeled limit and the highest admissible whole-cent bid in USD per share | [Result code](chapters/business-valuation/analysis.R#L78) |
| Figure 17.4 | The pilot decision. Time zero is today and time one is one year later. Amounts are USD millions. The common annual discount rate is 11%. Bold actions on the pilot branch are the decisions taken after observing demand | [Result code](chapters/business-valuation/analysis.R#L89) |
| Table 17.15 | Contributions to expected year-one payoff by demand state. The last two columns are probability-weighted USD millions before the pilot fee | [Result code](chapters/business-valuation/analysis.R#L89) |
| Table 17.16 | Values of declining, committing and running a pilot. Monetary amounts are USD millions at the dates shown | [Result code](chapters/business-valuation/analysis.R#L89) |
| Table 17.17 | Joint probabilities of the pilot signal and each demand state. Payoff is the expected rollout payoff conditional on the signal, in USD millions at year one | [Result code](chapters/business-valuation/buyer.R#L146) |
| Figure 17.5 | Values per share at March 4, 2026. The buyer ceiling is shown to six decimals. The last admissible whole-cent bid is USD 70.38 | [Result code](chapters/business-valuation/analysis.R#L98) |

## 18. Payoff Functions

| Result | Caption | Source |
| --- | --- | --- |
| Figure 18.1 | Payoffs of European option positions. Stock prices and terminal payoffs are dollars per underlying unit | [Result code](chapters/payoff-functions/analysis.R#L11) |
| Figure 18.2 | Long and short stock profits. Stock prices and profits are dollars per underlying unit; initial cash flows are not accrued | [Result code](chapters/payoff-functions/analysis.R#L49) |
| Figure 18.3 | Long and short zero coupon bond payoffs. Stock prices and terminal payoffs are dollars per underlying unit | [Result code](chapters/payoff-functions/analysis.R#L81) |
| Figure 18.4 | Covered-call profit; the short put payoff shape shifted upward by 15. Stock prices and profits are dollars per underlying unit; initial cash flows are not accrued | [Result code](chapters/payoff-functions/analysis.R#L113) |
| Figure 18.5 | Covered-call profit near the strike and break-even points (zoom). Stock prices and profits are dollars per underlying unit; initial cash flows are not accrued | [Result code](chapters/payoff-functions/analysis.R#L146) |
| Figure 18.6 | Synthetic short put payoff from stock net of the strike and a short call. Stock prices and terminal payoffs are dollars per underlying unit | [Result code](chapters/payoff-functions/analysis.R#L187) |

## 19. Options Properties

| Result | Caption | Source |
| --- | --- | --- |
| Table 19.1 | Black--Scholes call and put values for the at-the-money example. Prices are per underlying unit, with one-year maturity | [Result code](chapters/options-properties/analysis.R#L5) |
| Figure 19.1 | Call price as a function of \(S_0\). Prices and values are dollars per underlying unit; maturity is one year | [Result code](chapters/options-properties/analysis.R#L21) |
| Figure 19.2 | Put price as a function of \(S_0\). Prices and values are dollars per underlying unit; maturity is one year | [Result code](chapters/options-properties/analysis.R#L33) |
| Figure 19.3 | Call and put prices as a function of \(S_0\) (zoom). Prices and values are dollars per underlying unit; maturity is one year | [Result code](chapters/options-properties/analysis.R#L45) |
| Figure 19.4 | Option values as a function of \(S_0\) including option bounds. Prices and values are dollars per underlying unit; maturity is one year | [Result code](chapters/options-properties/analysis.R#L71) |
| Figure 19.5 | Call and put option bounds under the example parameters. Prices and values are dollars per underlying unit; maturity is one year | [Result code](chapters/options-properties/analysis.R#L103) |
| Figure 19.6 | Call values as \(S_0\) and \(σ \) increase, with price bounds. Prices are dollars per underlying unit; maturity is one year and volatility is annual standard deviation in decimals | [Result code](chapters/options-properties/analysis.R#L139) |
| Figure 19.7 | Put option changes as \(S_0\) and \(σ \) increase: the role of bounds. Prices are dollars per underlying unit; maturity is one year and volatility is annual standard deviation in decimals | [Result code](chapters/options-properties/analysis.R#L172) |
| Figure 19.8 | Put option changes as \(S_0\) and \(σ \) increase: the role of bounds (zoom). Prices are dollars per underlying unit; maturity is one year and volatility is annual standard deviation in decimals | [Result code](chapters/options-properties/analysis.R#L205) |
| Figure 19.9 | Call value as \(S_0\) and \(K\) change, a plane view. Prices and values are dollars per underlying unit; maturity is one year | [Result code](chapters/options-properties/analysis.R#L238) |
| Figure 19.10 | Call value as \(S_0\) and \(K\) change, a contour view. Stock prices, strikes and contour values are dollars per underlying unit; maturity is one year | [Result code](chapters/options-properties/analysis.R#L261) |
| Figure 19.11 | European put value by maturity under the example parameters. T is in years; stock prices and present values are dollars per underlying unit | [Result code](chapters/options-properties/analysis.R#L290) |
| Figure 19.12 | Put decomposition: black is the put, blue the discounted-strike term, red the stock term; the red point marks the one-year put. T is in years; stock prices and present values are dollars per underlying unit | [Result code](chapters/options-properties/analysis.R#L304) |
| Figure 19.13 | European put value as \(S_0\) and \(T\) change: a plane. T is in years; stock prices and present values are dollars per underlying unit | [Result code](chapters/options-properties/analysis.R#L326) |
| Figure 19.14 | European put value across stock prices and maturities, contour view. T is in years; stock prices and put-price contours are dollars per underlying unit | [Result code](chapters/options-properties/analysis.R#L348) |
| Figure 19.15 | Portfolio A and C payoffs, the put-call parity. Stock prices and terminal payments are dollars per underlying unit | [Result code](chapters/options-properties/analysis.R#L385) |
| Figure 19.16 | Portfolio A and C payoffs, \((S_T,K)\). Stock prices and terminal payments are dollars per underlying unit | [Result code](chapters/options-properties/analysis.R#L421) |
| Figure 19.17 | Synthetic stock terminal payoff from a long call, a long bond and a short put; initial cost is separate. Stock prices and terminal payments are dollars per underlying unit | [Result code](chapters/options-properties/analysis.R#L441) |
| Figure 19.18 | Synthetic bond: terminal payoff \(K\), initial value \(Ke^-rT\). Stock prices and terminal payments are dollars per underlying unit | [Result code](chapters/options-properties/analysis.R#L470) |
| Table 19.2 | Hypothetical one-dollar parity violation: initial cash flows and terminal payments. Cash flows are dollars for one-unit positions, with one-year maturity | [Result code](chapters/options-properties/analysis.R#L1145) |
| Table 19.3 | Common executable parity bounds on the forward, in index points, for three SPXW expirations. Each row checks 27 matched strikes | [Result code](chapters/options-properties/analysis.R#L1147) |
| Figure 19.19 | Three maturity slices of the SPXW implied-volatility surface fitted to the Cboe demonstration snapshot. Points are evaluations of the fit | [Result code](chapters/options-properties/analysis.R#L1152) |
| Table 19.4 | Asset proceeds allocated at maturity when the debt promises 100. All amounts are in illustrative monetary units | [Result code](chapters/options-properties/run.R#L9) |
| Table 19.5 | Holdings, price and pricing weight for the two-state call. One call covers one share; maturity is three months | [Result code](chapters/options-properties/analysis.R#L1140) |
| Figure 19.20 | Implied option rate versus assumed stock growth rate. Both axes show annual continuously compounded rates in decimals; option maturity is three months | [Result code](chapters/options-properties/analysis.R#L561) |
| Table 19.6 | European and American option values by binomial step count and Black--Scholes benchmark. All prices are dollars per underlying unit, with one-year maturity; steps are counts | [Result code](chapters/options-properties/analysis.R#L603) |
| Table 19.7 | CRR pricing weights, European call values and absolute Black-Scholes errors. Probability is a decimal proportion; prices and errors are per underlying unit, with one-year maturity | [Result code](chapters/options-properties/analysis.R#L1161) |
| Figure 19.21 | One-step binomial and Black-Scholes comparison. Prices and values are dollars per underlying unit; maturity is one year | [Result code](chapters/options-properties/analysis.R#L616) |
| Figure 19.22 | Binomial and Black-Scholes convergence, a zoom view. Prices and values are dollars per underlying unit; maturity is one year | [Result code](chapters/options-properties/analysis.R#L631) |
| Figure 19.23 | Binomial and Black-Scholes convergence; black is the common benchmark and coloured curves use 2, 3, 4 and 20 steps. Prices and values are dollars per underlying unit; maturity is one year | [Result code](chapters/options-properties/analysis.R#L663) |
| Table 19.8 | Stock-price nodes in the original ten-step binomial matrix. Stock prices are dollars per share; column headings are time in years. Row is the original matrix row | [Result code](chapters/options-properties/analysis.R#L710) |
| Table 19.9 | Stock price paths | [Result code](chapters/options-properties/analysis.R#L720) |
| Figure 19.24 | \(S_t\) binomial paths from \(S_0\) to \(S_T\). Time is in years and stock prices are dollars per share; ten steps span one year | [Result code](chapters/options-properties/analysis.R#L725) |
| Table 19.10 | European and American values in the two-step, two-year option example. Values are USD per underlying unit | [Result code](chapters/options-properties/analysis.R#L742) |
| Table 19.11 | American put at year one: exercise and continuation values in dollars. Values are per underlying unit; one year remains to expiry | [Result code](chapters/options-properties/analysis.R#L1166) |
| Figure 19.25 | American put early-exercise premium across stock prices: one-year maturity. Stock prices and the early-exercise premium are dollars per underlying unit | [Result code](chapters/options-properties/analysis.R#L747) |
| Figure 19.26 | Five years of simulated simple returns for asset A. After the initial zero reference, each bar shows \(u=0.46\) or \(-d=-0.34\) | [Result code](chapters/options-properties/analysis.R#L777) |
| Figure 19.27 | Five-year wealth from one dollar invested in asset A | [Result code](chapters/options-properties/analysis.R#L797) |
| Figure 19.28 | Thirty-year wealth from one dollar invested in asset A | [Result code](chapters/options-properties/analysis.R#L833) |
| Figure 19.29 | Thirty-year wealth in asset A, sample of simulated paths | [Result code](chapters/options-properties/analysis.R#L871) |
| Figure 19.30 | Thirty-year wealth in asset A, sample of terminal-losing paths | [Result code](chapters/options-properties/analysis.R#L906) |
| Figure 19.31 | Log wealth in asset A, sample of terminal-losing paths. The scale is the natural logarithm of wealth relative to the initial dollar | [Result code](chapters/options-properties/analysis.R#L925) |
| Figure 19.32 | Log wealth in asset A, sample of simulated paths. The scale is the natural logarithm of wealth relative to the initial dollar | [Result code](chapters/options-properties/analysis.R#L946) |
| Table 19.12 | Terminal value of USD 1 in asset A after thirty years: 10,000 simulations | [Result code](chapters/options-properties/analysis.R#L969) |
| Table 19.13 | First six years of the illustrative wealth paths for assets A, B and portfolio C. Each column is dollar wealth from one initial dollar, not a net return | [Result code](chapters/options-properties/analysis.R#L1060) |
| Figure 19.33 | Thirty-year wealth in A, B and rebalanced C, one path | [Result code](chapters/options-properties/analysis.R#L1065) |
| Figure 19.34 | Log terminal wealth in A, B and rebalanced C at year 30. The scale is the natural logarithm of terminal wealth relative to the initial dollar | [Result code](chapters/options-properties/analysis.R#L1085) |
| Figure 19.35 | Empirical probability masses of log terminal wealth in A and rebalanced C at year 30. Log wealth is relative to the initial dollar; probability masses are proportions, not densities | [Result code](chapters/options-properties/analysis.R#L1110) |

## 20. Wiener Processes

| Result | Caption | Source |
| --- | --- | --- |
| Figure 20.1 | One track and 2,000 simulated particles in still water. Both position coordinates are in micrometers. The curves below give the model density per micrometer for the horizontal coordinate. The scale stays fixed across photographs | [Result code](chapters/wiener-processes/analysis.R#L798) |
| Figure 20.2 | One Wiener path over 10,000 steps; blue marks level 25 at time zero and orange the terminal level 26.2. Time is in years; additive levels use the illustrative process scale | [Result code](chapters/wiener-processes/analysis.R#L11) |
| Figure 20.3 | One hundred Wiener paths over 10,000 steps, starting at 25; orange marks the terminal sample mean. Time is in years; additive levels use the illustrative process scale | [Result code](chapters/wiener-processes/analysis.R#L40) |
| Table 20.1 | Terminal-value statistics for 100 Wiener paths starting at 25. The horizon is five years; values use the illustrative additive-level scale | [Result code](chapters/wiener-processes/analysis.R#L82) |
| Figure 20.4 | Wiener levels and increments over five years and the first month. Time is in years; levels and increments use the same illustrative process scale | [Result code](chapters/wiener-processes/analysis.R#L87) |
| Figure 20.5 | A fixed Wiener path observed at four grid resolutions. Time is in years and the vertical scale gives the level of the process | [Result code](chapters/wiener-processes/analysis.R#L121) |
| Figure 20.6 | Accumulated generalized Wiener level, deterministic drift and stochastic component. Levels use an illustrative process scale over fifty years | [Result code](chapters/wiener-processes/analysis.R#L197) |
| Figure 20.7 | Generalized Wiener path, enlarged view. The window is the first year; levels use the illustrative process scale | [Result code](chapters/wiener-processes/analysis.R#L225) |
| Figure 20.8 | Generalized Wiener paths with drift coefficients 0.30 and 0.15. Drift coefficients are process-level units per year; the shared diffusion is 1.5 level units per square root of a year | [Result code](chapters/wiener-processes/analysis.R#L255) |
| Figure 20.9 | Generalized Wiener paths with diffusion coefficients 1.5 and 3.0. Diffusion coefficients are process-level units per square root of a year; drift is 0.30 level units per year | [Result code](chapters/wiener-processes/analysis.R#L288) |
| Table 20.2 | A ten-week Euler stock-price path. Prices and next-week changes are dollars per share; normal shocks are dimensionless | [Result code](chapters/wiener-processes/analysis.R#L343) |
| Figure 20.10 | Fixed and proportional dollar exposures. The additive rule is calibrated at USD 100. Both paths start at USD 50 and use the same weekly innovations. The proportional path uses the Euler update | [Result code](chapters/wiener-processes/analysis.R#L847) |
| Figure 20.11 | Simulated correlated processes x1 and x2. Levels use the illustrative process scale over one year; the shock correlation is a dimensionless 0.8 | [Result code](chapters/wiener-processes/analysis.R#L363) |
| Table 20.3 | Normal-integral components and existing Black-Scholes function values. Monetary entries are present values per underlying unit, with one-year maturity | [Result code](chapters/wiener-processes/analysis.R#L524) |
| Table 20.4 | Reading a call value from a temperature profile. The call is expressed in the transformed coordinates | [Result code](chapters/wiener-processes/analysis.R#L688) |
| Figure 20.12 | Heat spreading from the center of a rod and the value of a European call before expiration. Each line style pairs elapsed seconds in A with months remaining in B. The clocks have different units. The strike is USD 50, the continuously compounded rate is 5% and annual volatility is 30% | [Result code](chapters/wiener-processes/analysis.R#L610) |
| Figure 20.13 | A metal rod as an analog computer. Each row pairs elapsed time with time to expiration. The dots mark the readings for a USD 50 stock and strike. Dashed curves retain the starting profiles. Only the central six centimeters of the simulated rod are shown | [Result code](chapters/wiener-processes/analysis.R#L702) |
| Table 20.5 | One-year call at the strike. Spacing is in log units. Both premiums and the absolute difference are in USD per share | [Result code](chapters/wiener-processes/analysis.R#L671) |
| Table 20.6 | One-year call at two annual volatilities. D is half the annual variance rate. The probe position is measured from the midpoint. Prices are per share today | [Result code](chapters/wiener-processes/analysis.R#L786) |
| Figure 20.14 | Four profiles at three readings of their respective clocks. A shows temperature, B and C show position density per scaled unit, and D shows the call value carried to expiration. D uses a USD 50 strike. The dots follow the origin of each horizontal scale | [Result code](chapters/wiener-processes/analysis.R#L889) |
| Figure 20.15 | Interference on an ideal ring. Two coherent preparations have the same initial position density. Their densities separate after a quarter cycle of relative phase. Randomly choosing one component or the other gives the uniform dotted line | [Result code](chapters/wiener-processes/analysis.R#L930) |
| Table 20.7 | A one-year call valued at five intermediate dates under Q, including the two endpoints. The first columns give months elapsed and remaining. Dollar amounts are per share | [Result code](chapters/wiener-processes/analysis.R#L970) |
| Table 20.8 | October SPXW calls in index points. The two model columns use the volatilities implied by the bid and ask at strike 4,450 for all three strikes | [Result code](chapters/wiener-processes/analysis.R#L979) |
| Figure 20.16 | Euler approximation, 100 half-year paths; horizontal red lines are exact-lognormal terminal quantiles at T, not pathwise bands. Stock prices are dollars per underlying unit | [Result code](chapters/wiener-processes/analysis.R#L411) |
| Figure 20.17 | Euler approximation, 1,000 half-year paths; horizontal lines mark exact-lognormal terminal quantiles at T, not pathwise bands. Stock prices are dollars per underlying unit | [Result code](chapters/wiener-processes/analysis.R#L478) |
| Table 20.9 | Half-year terminal stock-price summaries from 20,000 common-shock GBM paths. All price statistics are dollars per share | [Result code](chapters/wiener-processes/analysis.R#L550) |
| Table 20.10 | Half-year Euler mean bias and paired Euler-minus-exact differences. Bias, differences and standard errors are dollars per share; steps count time intervals | [Result code](chapters/wiener-processes/analysis.R#L554) |
| Figure 20.18 | Euler and exact GBM transitions on the same first path; 12 intervals over half a year | [Result code](chapters/wiener-processes/analysis.R#L556) |
| Table 20.11 | Half-year terminal-price dispersion and precision of the exact sample mean. Mean, path SD and mean SE are dollars per share; paths are simulation counts | [Result code](chapters/wiener-processes/analysis.R#L584) |
| Table 20.12 | Sampling uncertainty for the original Euler terminal coverage proportion. Coverage refers to half-year terminal prices; probabilities, limits and SE use decimal proportions | [Result code](chapters/wiener-processes/analysis.R#L598) |
| Table 20.13 | One-year European option Monte Carlo prices and Black-Scholes references. Prices and price SE are dollars per underlying unit; Error / SE is dimensionless | [Result code](chapters/wiener-processes/analysis.R#L603) |
| Table 20.14 | Observed maxima and terminal barrier-call payments (USD) under two monitoring grids. Both paths end at USD 55 | [Result code](chapters/wiener-processes/analysis.R#L605) |

## 21. Greeks

| Result | Caption | Source |
| --- | --- | --- |
| Table 21.1 | Hypothetical Day 0 inputs and accounting conventions | [Result code](chapters/greeks/analysis.R#L20) |
| Table 21.2 | Initial short straddle; a negative contract count denotes a short position | [Result code](chapters/greeks/analysis.R#L29) |
| Table 21.3 | Per-share European option values and the five main sensitivities at Day 0 | [Result code](chapters/greeks/analysis.R#L45) |
| Table 21.4 | Predeclared wing widths with the common contract count; all bound terminal option payments. Wing premiums are total USD for two ten-contract legs; residual delta is in underlying-unit equivalents | [Result code](chapters/greeks/analysis.R#L59) |
| Figure 21.1 | Terminal option payments before premiums, funding and fees. Vertical guides identify strikes 45, 50 and 55; the adjusted payment is bounded below by USD 5,000 in outflow. Stock prices are USD per underlying unit; payments are totals for the whole option book at the half-year expiry | [Result code](chapters/greeks/analysis.R#L260) |
| Table 21.5 | Separate option and cash ledgers in USD; no broker margin schedule is imposed | [Result code](chapters/greeks/analysis.R#L85) |
| Table 21.6 | Signed contracts in the initial and adjusted books; each contract covers 100 units | [Result code](chapters/greeks/analysis.R#L89) |
| Table 21.7 | Option-position values and sensitivities after quantities and multipliers; cash is separate | [Result code](chapters/greeks/analysis.R#L87) |
| Table 21.8 | Worst terminal account outcome under the stated premiums, cash accrual and liquidation-fee convention; USD | [Result code](chapters/greeks/analysis.R#L192) |
| Table 21.9 | Immediate spot changes for the initial option position; all value changes and errors are USD | [Result code](chapters/greeks/analysis.R#L105) |
| Table 21.10 | Predeclared hypothetical states; future cash accrues at the inception rate and rate shocks occur at Day 0. Volatility is annual standard deviation in decimals; the rate is annual continuously compounded | [Result code](chapters/greeks/analysis.R#L118) |
| Table 21.11 | Full option revaluation at the stated date, before liquidating; negative values are liabilities in USD | [Result code](chapters/greeks/analysis.R#L133) |
| Table 21.12 | Liquidation profit in excess of the common cash benchmark, after entry and exit fees; USD | [Result code](chapters/greeks/analysis.R#L137) |
| Table 21.13 | Sensitivities recalculated in two future states; daily theta and one-percentage-point vega and rho. Both states are at Day 30; units denote underlying-unit equivalents | [Result code](chapters/greeks/analysis.R#L150) |
| Table 21.14 | Immediate rate shocks: option-value changes and account profit after round-trip fees, in USD | [Result code](chapters/greeks/analysis.R#L175) |
| Figure 21.2 | Funded excess profit after thirty days across stock prices, with volatility 0.30 and rate 0.05; the fee convention is common to both books. Volatility is annual standard deviation in decimals and the rate is annual continuously compounded | [Result code](chapters/greeks/analysis.R#L297) |
| Figure 21.3 | Recalculated gamma across Day 0 stock prices; volatility is 0.30, remaining maturity 0.5 years and the rate 0.05. Volatility is annual standard deviation in decimals and the rate is annual continuously compounded | [Result code](chapters/greeks/analysis.R#L324) |
| Table 21.15 | Higher-order option-position derivatives with explicit volatility scaling | [Result code](chapters/greeks/analysis.R#L212) |
| Table 21.16 | Immediate adjusted-position changes with joint spot and volatility shocks; exact and Taylor values in USD. Stock-price shocks are USD per underlying unit; volatility shocks are percentage points of annual volatility | [Result code](chapters/greeks/analysis.R#L227) |
| Figure 21.4 | Adjusted option-value changes with an immediate 5-percentage-point volatility rise; full revaluation and local approximations, with time and the rate fixed | [Result code](chapters/greeks/analysis.R#L349) |
| Table 21.17 | A predeclared sixty-calendar-day stress path, linearly interpolated between these knots. Volatility is annual standard deviation in decimals | [Result code](chapters/greeks/analysis.R#L234) |
| Table 21.18 | Hypothetical close-out snapshots along the fixed path; the positions are not rebalanced or liquidated daily. Gamma is underlying-unit equivalents per USD of stock-price change | [Result code](chapters/greeks/analysis.R#L258) |
| Figure 21.5 | Funded excess profit along the declared sixty-day state sequence; each mark includes hypothetical liquidation fees, with no interim trades | [Result code](chapters/greeks/analysis.R#L376) |
| Table 21.19 | Premium debit, starting vega per volatility percentage point, and stressed profit or loss after entry for the SPXW book. All amounts are USD | [Result code](chapters/greeks/analysis.R#L398) |
