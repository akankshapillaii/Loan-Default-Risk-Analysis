# Loan Default Risk Analysis

## Problem statement
Which types of borrowers are most likely to miss loan payments, and does the lender's loan grade actually separate safe borrowers from risky ones?

This project cleans a public loan dataset, analyses default patterns with SQL (PostgreSQL), and presents the results in an interactive Power BI dashboard.

**Dataset:** [Credit Risk Dataset on Kaggle](https://www.kaggle.com/datasets/laotse/credit-risk-dataset), 32,581 rows and 12 columns (borrower age, income, home ownership, employment length, loan purpose, loan grade, loan amount, interest rate, loan status, loan amount as a share of income, prior default flag, credit history length).

**Key terms**
- **Default:** the borrower stopped paying the loan back.
- **Default rate:** defaults divided by total loans, shown as a percentage.
- **Loan grade:** a risk grade from A (safest) to G (riskiest) that is already in the dataset.

## Key findings
**Overall:** 7,088 of 32,409 loans defaulted, an overall default rate of **21.87%**.

### 1. The lender's loan grade tracks real risk
Default rate rises at every step from grade A to grade G:

| Grade | Loans | Default rate |
|---|---|---|
| A | 10,702 | 9.96% |
| B | 10,384 | 16.32% |
| C | 6,436 | 20.76% |
| D | 3,619 | 59.05% |
| E | 963 | 64.49% |
| F | 241 | 70.54% |
| G | 64 | 98.44% |

- The biggest jump is between grades C and D, where the rate roughly triples.
- Grades D to G are about 15% of all loans (4,887 of 32,409) but about 42% of all defaults (2,991 of 7,088).
- **Suggested action:** review loans in grades D to G more closely before approval, and monitor how many loans fall into these grades.
- Grade G has only 64 loans, so its 98.44% is very high but based on a small group.

## Data cleaning
| Step | Result |
|---|---|
| Rows loaded | 32,581 |
| Rows after cleaning | 32,409 |
| Rows removed | 172 (about 0.5%) |

Cleaning rules:
- Removed exact duplicate rows.
- Removed impossible values: ages below 18 or above 100, employment length above 60 years, zero or negative income or loan amount, and any loan status that was not 0 or 1.
- **Kept** missing employment length and missing interest rate as blanks. Deleting them would lose real loans, and filling them with an average would invent data.

## Dashboard
The findings are also presented in an interactive Power BI dashboard.

![Dashboard preview](dashboard/dashboard_page1.png)

*(Add a screenshot of dashboard page 1 at this path.)*

- **Page 1:** KPI cards (total loans, defaults, default rate, average loan amount), default rate by loan grade, loan purpose and income band, with filters for home ownership and loan purpose. Bars above the overall 21.87% default rate are highlighted.
- **Page 2 (data quality):** *(add once built)* rows loaded vs rows after cleaning, and the issues found.

## Tools used
- **PostgreSQL (SQL):** loading, quality checks, cleaning, analysis, dashboard views
- **Power BI (DAX):** interactive dashboard
- **Python (pandas, basic):** cross-check of the SQL results

## Project structure
```
loan-default-risk-analysis/
├── README.md
├── sql/
│   ├── 01_create_load.sql
│   ├── 02_quality_checks.sql
│   ├── 03_cleaning.sql
│   ├── 04_kpi_overview.sql
│   ├── 05_default_analysis.sql
│   ├── 06_loan_grade_check.sql
│   ├── 07_powerbi_views.sql
│   └── 08_data_quality_summary.sql
├── python/
│   └── Loan_default_risk_analysis.py
└── dashboard/
    ├── loan_default_dashboard.pbix
    └── dashboard_page1.png
```

## How to run
1. Download the dataset from Kaggle (link above) and create a PostgreSQL database.
2. Run the SQL files in `sql/` in numeric order, from 01 to 08. Use your own file path when loading the CSV in step 01.
3. In Power BI Desktop, connect to the PostgreSQL database and load the views `vw_loans_dashboard` (and the data quality views for page 2).
4. Optional: run the Python script to cross-check the cleaning and default rate. Update the CSV path at the top of the script first.

## Python cross-check
Basic pandas was used to repeat the cleaning and calculate the default rate and the default rate by grade, as a second check on the SQL results.

*(Add the result once confirmed, for example: "pandas matched the SQL results: 32,409 rows and a 21.87% default rate".)*

## Limitations
- This analyses **past data only**. It is not a prediction model and not investment or lending advice.
- Results show **patterns, not causes**. A group defaulting more does not prove that the group's trait causes defaults.
- Small groups, such as loan grade G, should be read with care.
- The loan grade column comes from the dataset. It was checked, not rebuilt.

## What I would do next
- Look at how default rate changes with interest rate and loan size together.
- Test whether the patterns hold on a second dataset.
