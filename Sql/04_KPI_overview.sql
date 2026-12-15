-- 1 Loading the data

CREATE TABLE loans_raw (
    person_age                  INT,
    person_income               NUMERIC,
    person_home_ownership       VARCHAR(20),
    person_emp_length           NUMERIC,
    loan_intent                 VARCHAR(30),
    loan_grade                  CHAR(1),
    loan_amnt                   NUMERIC,
    loan_int_rate               NUMERIC,
    loan_status                 INT,
    loan_percent_income         NUMERIC,
    cb_person_default_on_file   CHAR(1),
    cb_person_cred_hist_length  INT
);

select * from loans_raw

-- 2 Quality Checks
-- Purpose: check the raw data for problems before cleanin

-- 1. How many rows?
SELECT COUNT(*) FROM loans_raw;

-- 2. Missing values per column
SELECT
    COUNT(*) FILTER (WHERE person_emp_length IS NULL) AS missing_emp_length,
    COUNT(*) FILTER (WHERE loan_int_rate IS NULL)     AS missing_int_rate
FROM loans_raw;

-- 3. Impossible values
SELECT COUNT(*) 
	FROM loans_raw WHERE person_age > 100;
SELECT COUNT(*) 
	FROM loans_raw WHERE person_emp_length > 60;

-- 4. Exact duplicate rows
SELECT COUNT(*) - COUNT(DISTINCT (loans_raw)) AS duplicate_rows
FROM loans_raw;

-- 5. Does job length make sense compared to age?
-- (someone cannot have worked longer than they have been alive)
SELECT COUNT(*) AS emp_length_longer_than_age
FROM loans_raw
WHERE person_emp_length > person_age;

-- 6. Does credit history make sense compared to age?
SELECT COUNT(*) AS cred_hist_longer_than_age
FROM loans_raw
WHERE cb_person_cred_hist_length > person_age;	

-- 7. Do the category columns have clean, expected values?
SELECT person_home_ownership, COUNT(*) FROM loans_raw GROUP BY 1 ORDER BY 2 DESC;
SELECT loan_intent,           COUNT(*) FROM loans_raw GROUP BY 1 ORDER BY 2 DESC;
SELECT loan_grade,            COUNT(*) FROM loans_raw GROUP BY 1 ORDER BY 1;
SELECT cb_person_default_on_file, COUNT(*) FROM loans_raw GROUP BY 1;

-- 8. Is loan_status only 0 or 1?
SELECT loan_status, COUNT(*) FROM loans_raw GROUP BY 1;

-- 9. Is the interest rate in a sensible range?
SELECT MIN(loan_int_rate) AS min_rate, MAX(loan_int_rate) AS max_rate
FROM loans_raw;

-- 10. Does loan_percent_income match loan_amnt / person_income?
SELECT COUNT(*) AS percent_income_mismatch
FROM loans_raw
WHERE ABS(loan_percent_income - (loan_amnt / NULLIF(person_income, 0))) > 0.02;

-- 3 Cleaning

CREATE TABLE loans_clean AS
SELECT DISTINCT *
FROM loans_raw
WHERE person_age BETWEEN 18 AND 100
  AND (person_emp_length IS NULL OR person_emp_length <= 60); (-- Removed 5 rows with age above 100)

SELECT * 
FROM loans_clean;

-- 4 KPI Overview

SELECT
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2) AS default_rate_pct
FROM loans_clean;

-- duplicates
SELECT
    (SELECT COUNT(*) FROM loans_raw) -
    (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM loans_raw) t) AS duplicate_rows;

-- bad ages
SELECT COUNT(*) FROM loans_raw WHERE person_age < 18 OR person_age > 100;

-- bad employment length
SELECT COUNT(*) FROM loans_raw WHERE person_emp_length > 60;
