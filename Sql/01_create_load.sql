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