-- Decision: how many patients do we really have?
SELECT COUNT(*) AS total_rows,
       COUNT(age) AS rows_with_age,
       COUNT(DISTINCT patient_id) AS unique_patients
FROM raw.patients;

-- Decision: how many visits ib total and unique visits  do we really have?
SELECT COUNT(*) AS total_visits, 
       COUNT(DISTINCT visit_id) AS unique_visits
FROM raw.visits;

-- Decision: which department handles the most visits?
SELECT department,
       COUNT(DISTINCT visit_id) AS visits
FROM raw.visits
GROUP BY department
ORDER BY visits DESC;

-- Decision: which department is busiest after standardising names?
SELECT CASE
           WHEN LOWER(TRIM(department)) = 'lab' THEN 'laboratory'
           ELSE LOWER(TRIM(department))
       END AS department_name,
       COUNT(DISTINCT visit_id) AS visits
FROM raw.visits
GROUP BY department_name
ORDER BY visits DESC;

-- Decision: what is the total and average visit bill?
SELECT SUM(amount) AS total_billed,
       ROUND(AVG(amount), 2) AS average_bill,
       COUNT(*) - COUNT(amount) AS missing_bills
FROM (
    SELECT visit_id,
           NULLIF(TRIM(REPLACE(bill_amount, 'GHS', '')), '')::NUMERIC AS amount
    FROM (SELECT DISTINCT visit_id, bill_amount FROM raw.visits) AS unique_visits
) AS cleaned
WHERE amount >= 0 OR amount IS NULL;


--Decision: where payment methods were used more than 500 times
SELECT CASE
           WHEN REPLACE(method)) = 'cash' THEN ''
           ELSE LOWER(TRIM(department))
       END AS department_name,
       COUNT(DISTINCT visit_id) AS visits
FROM raw.visits
GROUP BY department_name
ORDER BY visits DESC;

-- Decision: which payment methods were used more than 500 times?
SELECT CASE
           WHEN LOWER(TRIM(method)) = 'momo' THEN 'mobile money'
           ELSE LOWER(TRIM(method))
       END AS payment_method,
       COUNT(DISTINCT payment_id) AS payments
FROM raw.payments
GROUP BY payment_method
HAVING COUNT(DISTINCT payment_id) > 500
ORDER BY payments DESC;

-- Recommendation: review fees for cash handling and mobile money first,
-- since each was used in 800 payments.
-----NULLIF
SELECT patient_id,
       phone_number,
       NULLIF(phone_number, '') AS cleaned_phone
FROM raw.patients
WHERE patient_id = '47';

---Decision: showing the total payments received
SELECT SUM(amount_paid::NUMERIC) AS total_received
FROM raw.payments;

---Average of payments made
SELECT AVG(amount_paid::NUMERIC) AS typical_amount
FROM raw.payments;

--rounding to prevent distortion of amounts
SELECT ROUND(AVG(amount_paid::NUMERIC), 2) AS average_amount
FROM raw.payments;

---selecting distinct visits 
SELECT COUNT (*) AS unique_visits
FROM
(SELECT DISTINCT visit_id
FROM raw.visits) AS CLeaned_visits;

-- Decision: what is the provisional total billed?
SELECT SUM(amount) AS total_billed
FROM (
    SELECT DISTINCT visit_id,
           NULLIF(TRIM(REPLACE(bill_amount, 'GHS', '')), '')::NUMERIC AS amount
    FROM raw.visits
) AS cleaned_bills;

-- Report: how many rows are in each table?
SELECT 'visits' AS table_name, COUNT(*) AS row_count
FROM raw.visits
UNION ALL
SELECT 'payments', COUNT(*)
FROM raw.payments;