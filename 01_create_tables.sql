-- 01_create_tables.sql
-- Creates the transactions table for the PaySim dataset (PostgreSQL).
-- Column order matches the CSV so \copy works without a column list.

DROP TABLE IF EXISTS transactions;

CREATE TABLE transactions (
    step             INT,            -- 1 step = 1 hour of simulated time
    type             VARCHAR(20),    -- PAYMENT, TRANSFER, CASH_OUT, CASH_IN, DEBIT
    amount           NUMERIC(14,2),
    name_orig        VARCHAR(20),    -- sender
    oldbalance_org   NUMERIC(14,2),
    newbalance_orig  NUMERIC(14,2),
    name_dest        VARCHAR(20),    -- receiver
    oldbalance_dest  NUMERIC(14,2),
    newbalance_dest  NUMERIC(14,2),
    is_fraud         SMALLINT,       -- 1 = confirmed fraud
    is_flagged_fraud SMALLINT        -- 1 = flagged by the simulator's basic rule
);

-- Load the data from psql (run this line in psql, not in a GUI query window).
-- Change the path to where you saved the CSV.
-- \copy transactions FROM '/path/to/PS_20174392719_1491204439457_Log.csv' WITH (FORMAT csv, HEADER true);

-- Quick checks after loading
-- SELECT COUNT(*) FROM transactions;                       -- expect about 6.36 million
-- SELECT type, COUNT(*) FROM transactions GROUP BY type;   -- see the mix of transaction types
-- SELECT COUNT(*) FROM transactions WHERE amount IS NULL;  -- check for missing values
