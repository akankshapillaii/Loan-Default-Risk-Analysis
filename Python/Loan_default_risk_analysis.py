import pandas as pd

df = pd.read_csv(r"D:\Data Analytics Projects\Loan Default Risk Analysis - Project\credit_risk_dataset.csv")
print(df.shape)  
print(df.head())

# Quality checks on the raw data
print("Missing values per column:")
print(df.isnull().sum())
print("Duplicate rows:", df.duplicated().sum())

# Cleaning the data
clean = df.drop_duplicates()

clean = clean[
    clean["person_age"].between(18, 100)
    & (clean["person_emp_length"].isna() | (clean["person_emp_length"] <= 60))
    & (clean["person_income"] > 0)
    & (clean["loan_amnt"] > 0)
    & (clean["loan_status"].isin([0, 1]))
]

print("Rows after cleaning:", len(clean))

# Headline number
default_rate = clean["loan_status"].mean() * 100
print("Default rate:", round(default_rate, 2))

# Default rate by loan grade
by_grade = clean.groupby("loan_grade")["loan_status"].agg(
    total_loans="count", defaults="sum", default_rate="mean"
)
by_grade["default_rate"] = (by_grade["default_rate"] * 100).round(2)
print(by_grade)