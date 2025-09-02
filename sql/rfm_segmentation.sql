-- rfm_segmentation.sql
-- Purpose: Compute Recency, Frequency, Monetary for each customer and assign segments
-- Assumes `clean_transactions` exists.

-- 1) Establish a reference date (max transaction date as 'today')
WITH params AS (
  SELECT MAX(transaction_date) AS ref_date FROM clean_transactions
),
rfm_raw AS (
  SELECT
    t.customer_id,
    DATE_PART('day', (SELECT ref_date FROM params) - MAX(t.transaction_date))::INT AS recency_days,
    COUNT(*) AS frequency,
    SUM(t.amount)::NUMERIC(12,2) AS monetary
  FROM clean_transactions t
  GROUP BY t.customer_id
),

-- 2) Score each R, F, M from 1 (low) to 5 (high) using quintiles
quantiles AS (
  SELECT
    PERCENTILE_CONT(ARRAY[0.2,0.4,0.6,0.8]) WITHIN GROUP (ORDER BY recency_days) AS r_q,
    PERCENTILE_CONT(ARRAY[0.2,0.4,0.6,0.8]) WITHIN GROUP (ORDER BY frequency)    AS f_q,
    PERCENTILE_CONT(ARRAY[0.2,0.4,0.6,0.8]) WITHIN GROUP (ORDER BY monetary)     AS m_q
  FROM rfm_raw
),
scored AS (
  SELECT
    r.*,
    -- Recency: lower is better (reverse scoring)
    6 - (1 +
         (CASE WHEN r.recency_days <= (SELECT r_q[1] FROM quantiles) THEN 0
               WHEN r.recency_days <= (SELECT r_q[2] FROM quantiles) THEN 1
               WHEN r.recency_days <= (SELECT r_q[3] FROM quantiles) THEN 2
               WHEN r.recency_days <= (SELECT r_q[4] FROM quantiles) THEN 3
               ELSE 4 END)) AS r_score,

    -- Frequency: higher is better
    1 +
    (CASE WHEN r.frequency <= (SELECT f_q[1] FROM quantiles) THEN 0
          WHEN r.frequency <= (SELECT f_q[2] FROM quantiles) THEN 1
          WHEN r.frequency <= (SELECT f_q[3] FROM quantiles) THEN 2
          WHEN r.frequency <= (SELECT f_q[4] FROM quantiles) THEN 3
          ELSE 4 END) AS f_score,

    -- Monetary: higher is better
    1 +
    (CASE WHEN r.monetary <= (SELECT m_q[1] FROM quantiles) THEN 0
          WHEN r.monetary <= (SELECT m_q[2] FROM quantiles) THEN 1
          WHEN r.monetary <= (SELECT m_q[3] FROM quantiles) THEN 2
          WHEN r.monetary <= (SELECT m_q[4] FROM quantiles) THEN 3
          ELSE 4 END) AS m_score
  FROM rfm_raw r
),
final AS (
  SELECT
    customer_id,
    recency_days,
    frequency,
    monetary,
    r_score, f_score, m_score,
    (r_score*100 + f_score*10 + m_score) AS rfm_code,
    CASE
      WHEN r_score >=4 AND f_score >=4 AND m_score >=4 THEN 'Champions'
      WHEN r_score >=4 AND f_score >=3 THEN 'Loyal'
      WHEN r_score >=3 AND m_score >=4 THEN 'Big Spenders'
      WHEN r_score >=3 AND f_score >=2 THEN 'Potential Loyalists'
      WHEN r_score <=2 AND f_score <=2 AND m_score <=2 THEN 'At Risk'
      ELSE 'Others'
    END AS segment
  FROM scored
)
SELECT * FROM final;
