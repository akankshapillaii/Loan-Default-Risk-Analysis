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

-- 5 Default Analysis
-- Purpose: finding which borrower groups default more than the overall average
-- Runs on loans_clean

-- Q1. Default rate by loan purpose
SELECT
    loan_intent, COUNT(*) AS total_loans, SUM(loan_status) AS defaults,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2) AS default_rate_pct
FROM loans_clean
GROUP BY loan_intent
ORDER BY default_rate_pct DESC;

-- Q2. Default rate by income band
SELECT
    CASE
        WHEN person_income < 25000  THEN '1. Under 25K'
        WHEN person_income < 50000  THEN '2. 25K to 50K'
        WHEN person_income < 75000  THEN '3. 50K to 75K'
        WHEN person_income < 100000 THEN '4. 75K to 100K'
        ELSE '5. 100K and above'
    END AS income_band,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2) AS default_rate_pct
FROM loans_clean
GROUP BY income_band
ORDER BY income_band ASC;

-- Q3. Default rate by employment length
SELECT
    CASE
        WHEN person_emp_length IS NULL THEN '6. Unknown'
        WHEN person_emp_length < 2     THEN '1. Under 2 years'
        WHEN person_emp_length < 5     THEN '2. 2 to 5 years'
        WHEN person_emp_length < 10    THEN '3. 5 to 10 years'
        ELSE '4. 10 years and above'
    END AS employment_band,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2) AS default_rate_pct
FROM loans_clean
GROUP BY employment_band
ORDER BY employment_band;

-- Q4. Default rate by interest rate band
SELECT
    CASE
        WHEN loan_int_rate IS NULL THEN '5. Unknown'
        WHEN loan_int_rate < 8     THEN '1. Under 8%'
        WHEN loan_int_rate < 12    THEN '2. 8% to 12%'
        WHEN loan_int_rate < 16    THEN '3. 12% to 16%'
        ELSE '4. 16% and above'
    END AS interest_band,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2) AS default_rate_pct
FROM loans_clean
GROUP BY interest_band
ORDER BY interest_band;

-- 5  Default rate by loan size compared to income
SELECT
    CASE
        WHEN loan_percent_income < 0.10 THEN '1. Under 10% of income'
        WHEN loan_percent_income < 0.20 THEN '2. 10% to 20%'
        WHEN loan_percent_income < 0.30 THEN '3. 20% to 30%'
        ELSE '4. 30% and above'
    END AS loan_to_income_band,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2) AS default_rate_pct
FROM loans_clean
GROUP BY loan_to_income_band
ORDER BY loan_to_income_band;

-- Q6. Default rate by home ownership
SELECT
    person_home_ownership,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2) AS default_rate_pct
FROM loans_clean
GROUP BY person_home_ownership
ORDER BY default_rate_pct DESC;

-- Q7. Default rate by prior default on record
SELECT
    cb_person_default_on_file AS prior_default,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2) AS default_rate_pct
FROM loans_clean
GROUP BY cb_person_default_on_file
ORDER BY default_rate_pct DESC;

-- 6 Loan Grade Check
-- Purpose: check whether the default rate rises as the loan grade gets riskier

SELECT
    loan_grade,
    COUNT(*)                                      AS total_loans,
    SUM(loan_status)                              AS defaults,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2) AS default_rate_pct
FROM loans_clean
GROUP BY loan_grade
ORDER BY loan_grade;

-- 07_powerbi_views.sql
-- Purpose: one tidy table for the Power BI dashboard

DROP VIEW IF EXISTS vw_loans_dashboard;

CREATE VIEW vw_loans_dashboard AS
SELECT
    person_age,
    person_income,
    person_home_ownership,
    person_emp_length,
    loan_intent,
    loan_grade,
    loan_amnt,
    loan_int_rate,
    loan_status,
    loan_percent_income,
    cb_person_default_on_file,

    CASE WHEN loan_status = 1 THEN 'Defaulted' ELSE 'Repaid' END AS status_label,

    CASE
        WHEN person_income < 25000  THEN '1. Under 25K'
        WHEN person_income < 50000  THEN '2. 25K to 50K'
        WHEN person_income < 75000  THEN '3. 50K to 75K'
        WHEN person_income < 100000 THEN '4. 75K to 100K'
        ELSE '5. 100K and above'
    END AS income_band,

    CASE
        WHEN loan_percent_income < 0.10 THEN '1. Under 10% of income'
        WHEN loan_percent_income < 0.20 THEN '2. 10% to 20%'
        WHEN loan_percent_income < 0.30 THEN '3. 20% to 30%'
        ELSE '4. 30% and above'
    END AS loan_to_income_band
FROM loans_clean;

SELECT *
FROM vw_loans_dashboard;