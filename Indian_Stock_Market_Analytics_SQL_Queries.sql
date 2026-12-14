-- INDIAN STOCK MARKET DATA ANALYTICS
-- SQL practice / analysis script
-- Database: SQLite-compatible SQL
--
-- IMPORTANT:
-- Import your CSV files into tables using the table names below, or rename
-- the table references to match the names you create in your database.
-- This script is a supplementary SQL deliverable. It does not contain raw data.

-- 1. Suggested tables to create by importing the CSV files:
--    nifty50_raw          <- Nifty50_Raw_Data.csv
--    banknifty_raw        <- BankNifty_Raw_Data.csv
--    monthly_returns      <- Monthly_Returns.csv
--    sector_performance   <- Sector_Performance.csv
--    stock_performance    <- Stock_Performance.csv
--    volatility_analysis  <- Volatility_Analysis.csv

-- 2. Preview the imported data
SELECT * FROM nifty50_raw LIMIT 10;
SELECT * FROM banknifty_raw LIMIT 10;
SELECT * FROM monthly_returns LIMIT 10;
SELECT * FROM sector_performance;
SELECT * FROM stock_performance LIMIT 10;

-- 3. Nifty 50: calculate daily percentage return from closing prices.
--    Assumes columns are Date and Close.
SELECT
    Date,
    Close,
    (Close - LAG(Close) OVER (ORDER BY Date))
        * 100.0 / NULLIF(LAG(Close) OVER (ORDER BY Date), 0) AS Daily_Return_Pct
FROM nifty50_raw
ORDER BY Date;

-- 4. Find the best and worst months.
--    Assumes monthly_returns has Month and Monthly_Return columns.
SELECT Month, Monthly_Return
FROM monthly_returns
ORDER BY Monthly_Return DESC
LIMIT 1;

SELECT Month, Monthly_Return
FROM monthly_returns
ORDER BY Monthly_Return ASC
LIMIT 1;

-- 5. Compare sector performance.
--    Assumes sector_performance has Sector and Return columns.
SELECT Sector, Return
FROM sector_performance
ORDER BY Return DESC;

-- 6. Top 10 and bottom 10 stocks.
--    Assumes stock_performance has Stock and Return columns.
SELECT Stock, Return
FROM stock_performance
ORDER BY Return DESC
LIMIT 10;

SELECT Stock, Return
FROM stock_performance
ORDER BY Return ASC
LIMIT 10;

-- 7. Significant Nifty 50 daily movements (absolute return greater than 2%).
--    This query calculates daily returns before filtering.
WITH daily_returns AS (
    SELECT
        Date,
        (Close - LAG(Close) OVER (ORDER BY Date))
            * 100.0 / NULLIF(LAG(Close) OVER (ORDER BY Date), 0) AS Daily_Return_Pct
    FROM nifty50_raw
)
SELECT Date, Daily_Return_Pct
FROM daily_returns
WHERE ABS(Daily_Return_Pct) > 2
ORDER BY Date;

-- 8. Significant Bank Nifty daily movements (absolute return greater than 2%).
WITH bank_daily_returns AS (
    SELECT
        Date,
        (Close - LAG(Close) OVER (ORDER BY Date))
            * 100.0 / NULLIF(LAG(Close) OVER (ORDER BY Date), 0) AS Daily_Return_Pct
    FROM banknifty_raw
)
SELECT Date, Daily_Return_Pct
FROM bank_daily_returns
WHERE ABS(Daily_Return_Pct) > 2
ORDER BY Date;

-- 9. Count significant daily movements for both indices.
WITH nifty_moves AS (
    SELECT
        (Close - LAG(Close) OVER (ORDER BY Date))
            * 100.0 / NULLIF(LAG(Close) OVER (ORDER BY Date), 0) AS Daily_Return_Pct
    FROM nifty50_raw
),
bank_moves AS (
    SELECT
        (Close - LAG(Close) OVER (ORDER BY Date))
            * 100.0 / NULLIF(LAG(Close) OVER (ORDER BY Date), 0) AS Daily_Return_Pct
    FROM banknifty_raw
)
SELECT 'Nifty 50' AS Index_Name, COUNT(*) AS Significant_Days
FROM nifty_moves
WHERE ABS(Daily_Return_Pct) > 2
UNION ALL
SELECT 'Bank Nifty' AS Index_Name, COUNT(*) AS Significant_Days
FROM bank_moves
WHERE ABS(Daily_Return_Pct) > 2;

-- 10. Data quality checks: look for missing dates or closing prices.
SELECT COUNT(*) AS Missing_Date_Rows
FROM nifty50_raw
WHERE Date IS NULL OR TRIM(CAST(Date AS TEXT)) = '';

SELECT COUNT(*) AS Missing_Close_Rows
FROM nifty50_raw
WHERE Close IS NULL;
