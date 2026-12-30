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