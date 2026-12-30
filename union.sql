-- Report: how many rows are in each table? , using union
SELECT 'visits' AS table_name, COUNT(*) AS row_count
FROM raw.visits
UNION ALL
SELECT 'payments', COUNT(*)
FROM raw.payments;

--using inner join to join two tables based on a common row
SELECT raw.visits.visit_id,raw.patients.patient_name
FROM raw.visits
INNER JOIN raw.patients
ON raw.visits.patient_id = raw.patients.patient_id
LIMIT 10;

-- Is Ama Asante's record saved more than once?
SELECT patient_id, patient_name
FROM raw.patients
WHERE patient_id = (
    SELECT patient_id
    FROM raw.visits
    WHERE visit_id = '1007'
);

--removing duplicate patient records before joining
SELECT raw.visits.visit_id,
       unique_patients.patient_name
FROM raw.visits
INNER JOIN (
    SELECT DISTINCT patient_id, patient_name
    FROM raw.patients
) AS unique_patients
    ON raw.visits.patient_id = unique_patients.patient_id
ORDER BY raw.visits.visit_id
LIMIT 10;

-- Which visits have no matching patient?
SELECT raw.visits.visit_id,
       raw.visits.patient_id
FROM raw.visits
LEFT JOIN raw.patients
    ON raw.visits.patient_id = raw.patients.patient_id
WHERE raw.patients.patient_id IS NULL;