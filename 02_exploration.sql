-- 02_exploration.sql
-- First round of questions for the fraud project.

-- 1. Overall fraud rate
SELECT COUNT(*) AS total_txns,
       SUM(is_fraud) AS fraud_txns,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 3) AS fraud_pct
FROM transactions;

-- 2. Fraud rate by transaction type
SELECT type,
       COUNT(*) AS txns,
       SUM(is_fraud) AS fraud_txns,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 3) AS fraud_pct
FROM transactions
GROUP BY type
ORDER BY fraud_txns DESC;

-- 3. Fraud by amount bucket
SELECT CASE
         WHEN amount < 1000 THEN 'under 1k'
         WHEN amount < 10000 THEN '1k to 10k'
         WHEN amount < 100000 THEN '10k to 100k'
         WHEN amount < 1000000 THEN '100k to 1M'
         ELSE 'over 1M'
       END AS amount_bucket,
       COUNT(*) AS txns,
       SUM(is_fraud) AS fraud_txns,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 3) AS fraud_pct
FROM transactions
GROUP BY 1
ORDER BY MIN(amount);

-- 4. Fraud by simulated hour of day (step 1 = hour 1)
SELECT (step - 1) % 24 AS hour_of_day,
       COUNT(*) AS txns,
       SUM(is_fraud) AS fraud_txns
FROM transactions
GROUP BY 1
ORDER BY 1;

-- 5. A simple rule: transfers or cash outs that empty the sender's account.
--    precision = share of flagged transactions that really were fraud.
SELECT COUNT(*) AS flagged,
       SUM(is_fraud) AS caught,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS precision_pct
FROM transactions
WHERE type IN ('TRANSFER', 'CASH_OUT')
  AND oldbalance_org > 0
  AND newbalance_orig = 0;

-- 6. Recall for the same rule: how much of all fraud did it catch?
SELECT ROUND(100.0 *
       (SELECT SUM(is_fraud) FROM transactions
         WHERE type IN ('TRANSFER', 'CASH_OUT')
           AND oldbalance_org > 0 AND newbalance_orig = 0)
       / (SELECT SUM(is_fraud) FROM transactions), 2) AS recall_pct;
