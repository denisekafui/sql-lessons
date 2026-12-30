--scalar subqueries return a single query
-- Decision: which large payments should finance check first?
SELECT payment_id,
       visit_id,
       amount_paid::NUMERIC AS amount
FROM raw.payments
WHERE amount_paid::NUMERIC > (
    SELECT AVG(amount_paid::NUMERIC)
    FROM raw.payments
)
ORDER BY amount DESC, payment_id
LIMIT 10;


----counting payments below the average
SELECT COUNT(*) AS payments_below_average
FROM raw.payments
WHERE amount_paid::NUMERIC < (
    SELECT AVG(amount_paid::NUMERIC)
    FROM raw.payments
);

-- Decision: which payments are the largest?
SELECT payment_id,
       visit_id,
       amount_paid::NUMERIC AS amount
FROM raw.payments
WHERE amount_paid::NUMERIC = (
    SELECT MAX(amount_paid::NUMERIC)
    FROM raw.payments
)
ORDER BY payment_id;

-- Decision: which patients have used the laboratory?
SELECT DISTINCT patient_id,
       patient_name
FROM raw.patients
WHERE patient_id IN (
    SELECT patient_id
    FROM raw.visits
    WHERE LOWER(TRIM(department)) IN ('lab', 'laboratory')
)
ORDER BY patient_name
LIMIT 40;

-- Check: which visits have an unknown patient?
SELECT DISTINCT visit_id,patient_id 
FROM raw.visits
WHERE patient_id NOT IN (
SELECT patient_id
FROM raw.patients
WHERE patient_id IS NOT NULL,
WHERE LOWER(TRIM(department)) = 'dental'
);

-- Decision: which visits have at least one payment?
SELECT DISTINCT visits.visit_id,
       visits.bill_amount
FROM raw.visits AS visits
WHERE EXISTS (
    SELECT 1
    FROM raw.payments AS payments
    WHERE payments.visit_id = visits.visit_id
)
-- Decision: which visits does not  have at least one payment?
SELECT DISTINCT visits.visit_id,
       visits.bill_amount
FROM raw.visits AS visits
WHERE NOT EXISTS (
    SELECT 1
    FROM raw.payments AS payments
    WHERE payments.visit_id = visits.visit_id
)
--Problem: the finance manager wants each payment shown beside the average, to compare them at a glance.
-- Decision: how does each payment compare with the average?
SELECT payment_id,
       amount_paid::NUMERIC AS amount,
       (
           SELECT ROUND(AVG(amount_paid::NUMERIC), 2)
           FROM raw.payments
       ) AS average_payment
FROM raw.payments
ORDER BY payment_id
LIMIT 10;


-- Decision: how far is each payment from the average?
SELECT payment_id,
       amount_paid::NUMERIC AS amount,
       (
           SELECT ROUND(AVG(amount_paid::NUMERIC), 2)
           FROM raw.payments
       ) AS average_payment,
       amount_paid::NUMERIC - (
           SELECT ROUND(AVG(amount_paid::NUMERIC), 2)
           FROM raw.payments
       ) AS difference
FROM raw.payments
WHERE amount_paid::NUMERIC > (
    SELECT AVG(amount_paid::NUMERIC)
    FROM raw.payments
)
ORDER BY payment_id
LIMIT 10;

--Problem: the manager asks, "On average, how many visits does each patient make?" 
--You need two steps: count the visits for each patient, then average those counts.
-- Step 1: count the visits for each identified patient.
SELECT ROUND(AVG(visit_count), 2) AS average_visits
FROM (
  SELECT patient_id,
       COUNT(DISTINCT visit_id) AS visit_count
FROM raw.visits
WHERE patient_id <> '9999'
GROUP BY patient_id 
) AS patient_visits;