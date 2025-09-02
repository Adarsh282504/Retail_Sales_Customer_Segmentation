-- data_preprocessing.sql
-- Purpose: Clean transactions, standardize fields, and prepare a fact table for RFM.
-- Dialect: ANSI SQL (compatible with Postgres/BigQuery with minor tweaks)

-- 1) Create a clean transactions table
CREATE TABLE clean_transactions AS
SELECT
  CAST(TransactionID AS VARCHAR(20)) AS transaction_id,
  CAST(CustomerID AS VARCHAR(20)) AS customer_id,
  CAST(TransactionDate AS DATE)     AS transaction_date,
  TRIM(Category)                    AS category,
  CAST(Amount AS NUMERIC(12,2))     AS amount,
  INITCAP(TRIM(City))               AS city,
  INITCAP(TRIM(State))              AS state
FROM raw_transactions
WHERE Amount IS NOT NULL
  AND Amount > 0;

-- 2) Optional: ensure dates and duplicates are handled
-- Remove exact duplicate rows
DELETE FROM clean_transactions a
USING clean_transactions b
WHERE a.ctid < b.ctid
AND a.transaction_id = b.transaction_id;

-- 3) Add helpful indexes (Postgres)
-- CREATE INDEX idx_ct_cust ON clean_transactions(customer_id);
-- CREATE INDEX idx_ct_date ON clean_transactions(transaction_date);
