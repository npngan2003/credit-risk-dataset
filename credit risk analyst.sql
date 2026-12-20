select *
from credit_risk_dataset;

-- overview
-- có bao nhiêu hồ sơ khoản vay?
select count(*)
from credit_risk_dataset;

-- tổng số tiền vay 
select sum(loan_amnt)
from credit_risk_dataset;

-- bao nhiêu hồ sơ vỡ nợ?
select count(*)
from credit_risk_dataset
where loan_status = 1;

-- tỉ lệ vỡ nợ chung 
select 
round(100.0*sum(case when loan_status = 1 then 1 else 0 end)/count(*),2) as default_loan_pct
from credit_risk_dataset;

-- Mục đích nào có nhiều hồ sơ vay nhất?
select loan_intent,
count(*) as total_documents
from credit_risk_dataset
group by loan_intent
order by count(*) desc;

-- Mục đích nào chiếm nhiều tiền vay nhất?
select loan_intent,
sum(loan_amnt) as total_amnt
from credit_risk_dataset
group by loan_intent
order by loan_intent desc;

-- Tỷ lệ vỡ nợ khác nhau thế nào giữa các hạng vay A–G?
select loan_grade,
round(100.0*sum(case when loan_status = 1 then 1 else 0 end)/count(*),2) as default_loan_rate
from credit_risk_dataset
group by loan_grade
order by loan_grade;

-- Mục đích vay nào vừa có nhiều hồ sơ, vừa có tỷ lệ vỡ nợ cao?
select loan_intent,
count(*) as total_documents,
round(100.0*sum(case when loan_status = 1 then 1 else 0 end)/count(*),2) as default_loan_rate
from credit_risk_dataset
group by loan_intent
order by count(*) desc, round(100.0*sum(case when loan_status = 1 then 1 else 0 end)/count(*),2) desc;

-- Tỷ lệ vỡ nợ thay đổi thế nào giữa các nhóm có tỷ lệ tiền vay trên thu nhập khác nhau?
with loan_pct_categories as (
select loan_status,
loan_percent_income,
case when loan_percent_income <= 0.1 then 'low loan pct income'
     when loan_percent_income between 0.1 and 0.2 then 'mid loan pct income'
     when loan_percent_income between 0.2 and 0.3 then 'high loan pct income'
     when loan_percent_income >= 0.3 then 'extreme high loan pct income' end as loan_pct_category
from credit_risk_dataset)

select loan_pct_category,
round(100.0*sum(case when loan_status = 1 then 1 else 0 end)/count(*),2) as default_loan_rate
from loan_pct_categories
group by loan_pct_category;

-- Hồ sơ của nhóm đã từng vỡ nợ và nhóm chưa từng vỡ nợ có tỷ lệ vỡ nợ ở khoản vay đang xét chênh bao nhiêu?
with historical_default as (
select loan_status,
case when cb_person_default_on_file = 1 then 'prior default' else 'no prior default' 
     end as historical_default_category
from credit_risk_dataset)

select historical_default_category,
round(100.0*sum(case when loan_status = 1 then 1 else 0 end)/count(*),2) as default_loan_pct
from historical_default
group by historical_default_category;

-- Trong cùng nhóm số năm có lịch sử tín dụng, tỷ lệ vỡ nợ khác nhau thế nào giữa hai nhóm đã từng và chưa từng vỡ nợ?
with category as (
select loan_status,
case when cb_person_default_on_file = 1 then 'prior default' else 'no prior default' 
     end as historical_default_category,
case when cb_person_cred_hist_length between 2 and 4 then '2-4 years'
     when cb_person_cred_hist_length between 5 and 9 then '5-9 years'
     else '10+ years' end as credit_history_length
from credit_risk_dataset)

select historical_default_category,
credit_history_length,
round(100.0*sum(case when loan_status = 1 then 1 else 0 end)/count(*),2) as default_loan_pct
from category
group by historical_default_category, credit_history_length
order by credit_history_length;