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

-- Which visits have no matching patient? using left join
SELECT raw.visits.visit_id,
       raw.visits.patient_id
FROM raw.visits
LEFT JOIN raw.patients
    ON raw.visits.patient_id = raw.patients.patient_id
WHERE raw.patients.patient_id IS NULL;

--Decision:Query for visit with no payment records
SELECT raw.visits.visit_id,
       raw.visits.bill_amount
FROM raw.visits
LEFT JOIN raw.payments
    ON raw.visits.visit_id = raw.payments.visit_id
WHERE raw.payments.visit_id IS NULL;


*/joining three tables; here joing the two tables 
first then the third table will be later joined to earlier results*/

-- Show each visit with the patient's name.
-- Which visits have no payment recorded, and who made them?
SELECT DISTINCT raw.visits.visit_id,
       unique_patients.patient_name,
       raw.visits.bill_amount
FROM raw.visits
LEFT JOIN (
    SELECT DISTINCT patient_id, patient_name
    FROM raw.patients
) AS unique_patients
    ON raw.visits.patient_id = unique_patients.patient_id
LEFT JOIN raw.payments
    ON raw.visits.visit_id = raw.payments.visit_id
WHERE raw.payments.visit_id IS NULL
ORDER BY raw.visits.visit_id;


-- Which payments have no matching visit?
SELECT raw.payments.payment_id,
       raw.payments.visit_id,
       raw.payments.amount_paid
FROM raw.visits
FULL JOIN raw.payments
    ON raw.visits.visit_id = raw.payments.visit_id
WHERE raw.visits.visit_id IS NULL;

-- Every city paired with every department.
SELECT cities.city_name,
       departments.department_name
FROM (
    SELECT DISTINCT LOWER(TRIM(city)) AS city_name
    FROM raw.patients
) AS cities
CROSS JOIN (
    SELECT DISTINCT
           CASE
               WHEN LOWER(TRIM(department)) = 'lab' THEN 'laboratory'
               ELSE LOWER(TRIM(department))
           END AS department_name
    FROM raw.visits
) AS departments
ORDER BY cities.city_name, departments.department_name;

*/Problem: the manager wants to compare a patient's visits 
with each other, for example to see whether they returned to the same department.
/*

--Compare patient 2's visits with each other.
SELECT DISTINCT
       first_visit.visit_id AS first_id,
       first_visit.department AS first_department,
       second_visit.visit_id AS second_id,
       second_visit.department AS second_department
FROM raw.visits AS first_visit
INNER JOIN raw.visits AS second_visit
    ON first_visit.patient_id = second_visit.patient_id
   AND first_visit.visit_id < second_visit.visit_id
WHERE first_visit.patient_id = '2'
ORDER BY first_id, second_id;