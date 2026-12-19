CREATE TABLE branches (
    branch_id VARCHAR(10) PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(30) NOT NULL,
    region VARCHAR(30) NOT NULL,
    opening_date DATE NOT NULL,
    employee_count INT NOT NULL CHECK (employee_count > 0)
);

-- 2. Parent Table: customers
CREATE TABLE customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender VARCHAR(20) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(30) NOT NULL,
    customer_since DATE NOT NULL,
    kyc_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    segment VARCHAR(30) NOT NULL,
    annual_income DECIMAL(12, 2) NOT NULL,
    credit_score INT NOT NULL CHECK (credit_score BETWEEN 300 AND 900),
    is_active VARCHAR(5) NOT NULL DEFAULT 'Yes'
);

-- 3. Child Table: accounts
CREATE TABLE accounts (
    account_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL REFERENCES customers(customer_id),
    branch_id VARCHAR(10) NOT NULL REFERENCES branches(branch_id),
    account_type VARCHAR(30) NOT NULL,
    open_date DATE NOT NULL,
    close_date DATE,
    current_balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    interest_rate DECIMAL(5, 2) NOT NULL DEFAULT 0.00,
    overdraft_limit DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    status VARCHAR(20) NOT NULL DEFAULT 'Active'
);

-- 4. Child Table: loans
CREATE TABLE loans (
    loan_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL REFERENCES customers(customer_id),
    branch_id VARCHAR(10) NOT NULL REFERENCES branches(branch_id),
    loan_type VARCHAR(30) NOT NULL,
    principal_amount DECIMAL(15, 2) NOT NULL,
    interest_rate DECIMAL(5, 2) NOT NULL,
    tenure_months INT NOT NULL,
    disbursement_date DATE NOT NULL,
    maturity_date DATE NOT NULL,
    emi_amount DECIMAL(12, 2) NOT NULL,
    outstanding_balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    loan_status VARCHAR(20) NOT NULL DEFAULT 'Active',
    purpose VARCHAR(50) NOT NULL
);

-- 5. Child Table: loan_payments
CREATE TABLE loan_payments (
    payment_id VARCHAR(20) PRIMARY KEY,
    loan_id VARCHAR(20) NOT NULL REFERENCES loans(loan_id),
    payment_date DATE NOT NULL,
    scheduled_amount DECIMAL(12, 2) NOT NULL,
    paid_amount DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    principal_paid DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    interest_paid DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    penalty DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    days_late INT NOT NULL DEFAULT 0,
    payment_method VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL
);

-- 6. Child Table: cards
CREATE TABLE cards (
    card_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20) NOT NULL REFERENCES accounts(account_id),
    card_type VARCHAR(20) NOT NULL,
    issue_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    credit_limit DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    outstanding_balance DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    reward_points INT NOT NULL DEFAULT 0,
    is_active VARCHAR(5) NOT NULL DEFAULT 'Yes',
    network VARCHAR(30) NOT NULL
);

-- 7. Child Table: transactions
CREATE TABLE transactions (
    transaction_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20) NOT NULL REFERENCES accounts(account_id),
    transaction_date DATE NOT NULL,
    transaction_time TIME NOT NULL,
    transaction_type VARCHAR(30) NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    channel VARCHAR(30) NOT NULL,
    description VARCHAR(50),
    balance_after DECIMAL(15, 2) NOT NULL,
    status VARCHAR(20) NOT NULL
);

SELECT * FROM customers;
SELECT * FROM accounts;
SELECT * FROM branches;
SELECT * FROM cards;
SELECT * FROM transactions;
SELECT * FROM loans;
SELECT * FROM loan_payments;

---sprint 3
-- Total number of customers
select  count(*) as total_customers from customers;

---Total number of accounts
select count(*) as account_id from accounts;

--Different account types available
select distinct account_type from accounts;

--customers are currently active
select count(*) as active_customers
from customers
where is_active = 'Yes';

--Different transaction types available

select distinct transaction_type
from transactions;

--Total amount of completed transactions
select Distinct status from transactions;


select sum(amount) as total_completed_amount from transactions
where status = 'Completed';

--Different loan types available
select distinct loan_type from loans;

-- Total number of loans
select count(*) as total_loans from  loans;

--Different card types available

select distinct Card_type from Cards;

--Total outstanding loan balance
select sum(outstanding_balance) as toatal_outstanding_balance from loans;



--Sprint 4
-- SPRINT 4.1
-- Q1 Customer count and average income by segment
SELECT segment, COUNT(*) AS customers,
       ROUND(AVG(annual_income),2) AS avg_annual_income
FROM customers
GROUP BY segment ORDER BY customers DESC;

-- Q2 Demographic profile by gender
SELECT gender, COUNT(*) AS customers,
       ROUND(AVG(credit_score),1) AS avg_credit_score
FROM customers GROUP BY gender ORDER BY customers DESC;

-- Q3 Customer distribution by city/state
SELECT state, city, COUNT(*) AS customers
FROM customers GROUP BY state, city
ORDER BY customers DESC;

-- Q4 Income and credit score by segment
SELECT segment, ROUND(AVG(annual_income),2) AS avg_income,
       ROUND(AVG(credit_score),1) AS avg_credit_score,
       MIN(credit_score) AS min_score, MAX(credit_score) AS max_score
FROM customers GROUP BY segment ORDER BY avg_income DESC;

-- Q5 KYC and active status
SELECT kyc_status, is_active, COUNT(*) AS customer_count
FROM customers GROUP BY kyc_status, is_active
ORDER BY customer_count DESC;

-- Q6 Customer tenure (as of latest transaction date)
WITH project_date AS (
    SELECT MAX(transaction_date) AS today FROM transactions
)
SELECT c.customer_id, c.first_name, c.last_name, c.customer_since,
       p.today,
       (p.today - c.customer_since) AS tenure_days
FROM customers c CROSS JOIN project_date p
WHERE c.customer_since IS NOT NULL
ORDER BY tenure_days DESC;

-- SPRINT 4.2: ACCOUNT USAGE & BRANCH ACTIVITY
-- Q1 Accounts and balances by account type
SELECT account_type, COUNT(*) AS accounts,
       ROUND(SUM(current_balance),2) AS total_balance,
       ROUND(AVG(current_balance),2) AS avg_balance
FROM accounts GROUP BY account_type ORDER BY total_balance DESC;

-- Q2 Account status distribution
SELECT status, COUNT(*) AS accounts,
       ROUND(AVG(current_balance),2) AS avg_balance
FROM accounts GROUP BY status ORDER BY accounts DESC;

-- Q3 Accounts per customer (identify customers with multiple accounts)
SELECT c.customer_id, c.first_name, c.last_name,
       COUNT(a.account_id) AS account_count
FROM customers c JOIN accounts a ON a.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(a.account_id) > 1
ORDER BY account_count DESC;

-- Q4 Branch account and balance comparison
SELECT b.branch_id, b.branch_name, b.city, b.state,
       COUNT(a.account_id) AS account_count,
       ROUND(COALESCE(SUM(a.current_balance),0),2) AS total_balance
FROM branches b LEFT JOIN accounts a ON a.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name, b.city, b.state
ORDER BY total_balance DESC;

-- Q5 Average interest rate by account type
SELECT account_type, ROUND(AVG(interest_rate),2) AS avg_interest_rate
FROM accounts GROUP BY account_type ORDER BY avg_interest_rate DESC;

-- Q6 Active vs closed accounts
SELECT status, COUNT(*) AS account_count
FROM accounts GROUP BY status ORDER BY account_count DESC;

-- SPRINT 4.3: TRANSACTION PATTERNS
-- Q1 Transaction type: count, total and average amount (completed only)
SELECT transaction_type, COUNT(*) AS transaction_count,
       ROUND(SUM(amount),2) AS total_amount,
       ROUND(AVG(amount),2) AS avg_amount
FROM transactions WHERE LOWER(status) = 'completed'
GROUP BY transaction_type ORDER BY total_amount DESC;

-- Q2 Channel performance
SELECT channel, COUNT(*) AS transaction_count,
       ROUND(SUM(amount),2) AS total_amount
FROM transactions WHERE LOWER(status) = 'completed'
GROUP BY channel ORDER BY transaction_count DESC;

-- Q3 Common transaction descriptions
SELECT description, COUNT(*) AS occurrence_count,
       ROUND(SUM(amount),2) AS total_amount
FROM transactions GROUP BY description
ORDER BY occurrence_count DESC LIMIT 15;

-- Q4 Monthly trend
SELECT DATE_TRUNC('month', transaction_date)::date AS month,
       COUNT(*) AS transaction_count,
       ROUND(SUM(amount),2) AS total_amount
FROM transactions WHERE LOWER(status) = 'completed'
GROUP BY month ORDER BY month;

-- Q5 Transaction activity by account
SELECT a.account_id, a.account_type, COUNT(t.transaction_id) AS txn_count,
       ROUND(COALESCE(SUM(t.amount) FILTER (WHERE LOWER(t.status)='completed'),0),2)
          AS completed_amount
FROM accounts a LEFT JOIN transactions t ON t.account_id = a.account_id
GROUP BY a.account_id, a.account_type
ORDER BY completed_amount DESC;

-- Q6 Customer segment transaction comparison
SELECT c.segment, COUNT(t.transaction_id) AS txn_count,
       ROUND(SUM(t.amount) FILTER (WHERE LOWER(t.status)='completed'),2) AS completed_amount
FROM customers c
JOIN accounts a ON a.customer_id = c.customer_id
JOIN transactions t ON t.account_id = a.account_id
GROUP BY c.segment ORDER BY completed_amount DESC;

-- Q7 Latest transaction date (project's reference "today")
SELECT MAX(transaction_date) AS project_today FROM transactions;

-- SPRINT 4.4: LOAN PERFORMANCE & REPAYMENT
-- Q1 Loan portfolio by type
SELECT loan_type, COUNT(*) AS loan_count,
       ROUND(SUM(principal_amount),2) AS principal_total,
       ROUND(SUM(outstanding_balance),2) AS outstanding_total
FROM loans GROUP BY loan_type ORDER BY outstanding_total DESC;

-- Q2 Loan purpose and outstanding balance
SELECT purpose, COUNT(*) AS loans,
       ROUND(AVG(principal_amount),2) AS avg_principal,
       ROUND(SUM(outstanding_balance),2) AS outstanding_total
FROM loans GROUP BY purpose ORDER BY outstanding_total DESC;

-- Q3 Loan status distribution
SELECT loan_status, COUNT(*) AS loan_count,
       ROUND(SUM(outstanding_balance),2) AS outstanding_total
FROM loans GROUP BY loan_status ORDER BY loan_count DESC;

-- Q4 Late payments / penalty overview
SELECT
    b.branch_name,
    COUNT(l.loan_id) AS total_loans,
    SUM(l.outstanding_balance) AS total_outstanding
FROM branches b
JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_name
ORDER BY total_outstanding DESC;

-- Q5 Payment status and payment method
SELECT status, payment_method, COUNT(*) AS payment_count,
       ROUND(SUM(paid_amount),2) AS total_paid
FROM loan_payments GROUP BY status, payment_method
ORDER BY payment_count DESC;

-- Q6 Repayment behaviour by loan type
SELECT
    loan_id,
    payment_id,
    payment_date,
    paid_amount,
    days_late
FROM loan_payments
WHERE days_late > 0
ORDER BY days_late DESC;

-- Q7 Branch-level loan performance
SELECT b.branch_id, b.branch_name, b.city,
       COUNT(l.loan_id) AS loan_count,
       ROUND(SUM(l.principal_amount),2) AS principal_total,
       ROUND(SUM(l.outstanding_balance),2) AS outstanding_total
FROM branches b LEFT JOIN loans l ON l.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name, b.city
ORDER BY outstanding_total DESC;

--8. Which payment methods are most commonly used by customers?
SELECT
    payment_method,
    COUNT(*) AS total_payments,
    SUM(paid_amount) AS total_amount
FROM loan_payments
GROUP BY payment_method
ORDER BY total_payments DESC;

-- SPRINT 4.5: CARD USAGE & PRODUCT ENGAGEMENT
-- Q1 Card portfolio by card type
SELECT card_type, COUNT(*) AS card_count,
       ROUND(SUM(credit_limit),2) AS total_credit_limit,
       ROUND(SUM(outstanding_balance),2) AS total_outstanding,
       SUM(reward_points) AS total_reward_points
FROM cards GROUP BY card_type ORDER BY card_count DESC;

-- Q2 Active/inactive cards
SELECT is_active, COUNT(*) AS card_count,
       ROUND(AVG(outstanding_balance),2) AS avg_outstanding
FROM cards GROUP BY is_active;

-- Q3 Card utilization (avoid division by zero)
SELECT card_id, card_type, credit_limit, outstanding_balance,
       ROUND(100.0 * outstanding_balance / NULLIF(credit_limit,0),2) AS utilization_pct
FROM cards WHERE credit_limit > 0
ORDER BY utilization_pct DESC;

-- Q4 Card expiry status as of latest transaction date
WITH project_date AS (SELECT MAX(transaction_date) AS today FROM transactions)
SELECT c.card_id, c.card_type, c.expiry_date, p.today,
       CASE WHEN c.expiry_date < p.today THEN 'Expired'
            WHEN c.expiry_date <= p.today + INTERVAL '90 days' THEN 'Expires within 90 days'
            ELSE 'Valid beyond 90 days' END AS expiry_group
FROM cards c CROSS JOIN project_date p
WHERE c.expiry_date IS NOT NULL
ORDER BY c.expiry_date;

-- Q5 Cards by network
SELECT network, COUNT(*) AS card_count,
       ROUND(AVG(outstanding_balance),2) AS avg_outstanding
FROM cards GROUP BY network ORDER BY card_count DESC;

-- Q6 Customers with multiple banking products (aggregate product tables separately)
WITH account_counts AS (
    SELECT customer_id, COUNT(*) AS accounts_count FROM accounts GROUP BY customer_id
), loan_counts AS (
    SELECT customer_id, COUNT(*) AS loans_count FROM loans GROUP BY customer_id
), card_counts AS (
    SELECT a.customer_id, COUNT(c.card_id) AS cards_count
    FROM accounts a JOIN cards c ON c.account_id = a.account_id
    GROUP BY a.customer_id
)
SELECT cu.customer_id, cu.first_name, cu.last_name,
       COALESCE(ac.accounts_count,0) AS accounts_count,
       COALESCE(lc.loans_count,0) AS loans_count,
       COALESCE(cc.cards_count,0) AS cards_count
FROM customers cu
LEFT JOIN account_counts ac ON ac.customer_id = cu.customer_id
LEFT JOIN loan_counts lc ON lc.customer_id = cu.customer_id
LEFT JOIN card_counts cc ON cc.customer_id = cu.customer_id
WHERE COALESCE(ac.accounts_count,0) + COALESCE(lc.loans_count,0)
    + COALESCE(cc.cards_count,0) > 1
ORDER BY accounts_count + loans_count + cards_count DESC;

-- Q7 Cross-product customer summary
SELECT
    a.account_type,
    cd.card_type,
    COUNT(cd.card_id) AS total_cards,
    SUM(cd.credit_limit) AS total_credit_limit
FROM accounts a
JOIN cards cd ON a.account_id = cd.account_id
GROUP BY a.account_type, cd.card_type
ORDER BY total_cards DESC;


-- DATA QUALITY / IMPORT VALIDATION
SELECT 'customers' AS table_name, COUNT(*) AS rows_loaded FROM customers
UNION ALL SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL SELECT 'branches', COUNT(*) FROM branches
UNION ALL SELECT 'loans', COUNT(*) FROM loans
UNION ALL SELECT 'loan_payments', COUNT(*) FROM loan_payments
UNION ALL SELECT 'cards', COUNT(*) FROM cards
UNION ALL SELECT 'transactions', COUNT(*) FROM transactions;
