-- IDs sorted as text.
SELECT DISTINCT patient_id
FROM raw.patients
ORDER BY patient_id
LIMIT 10;

-- IDs sorted as numbers.
SELECT DISTINCT patient_id::INTEGER AS id_number
FROM raw.patients
ORDER BY id_number
LIMIT 10;

--visit ids sorted as numbers
SELECT DISTINCT visit_id::INTEGER AS Id_number
FROM raw.visits
ORDER BY id_number
LIMIT 12;
--replacing text
SELECT REPLACE('Lab', 'Lab', 'Laboratory') AS department_name;
--replacing text and also casting
SELECT REPLACE('GHS 100', 'GHS', '')::NUMERIC AS amount;

--trimming extra spaces from the name department
SELECT DISTINCT TRIM(department) AS department_name
FROM raw.visits;

-- Which cities do our patients come from?
SELECT DISTINCT LOWER(TRIM(city)) AS city_name
FROM raw.patients
ORDER BY city_name;

-- Decision: where should we run a health outreach?
SELECT LOWER(TRIM(city)) AS city_name,
       COUNT(DISTINCT patient_id) AS patients
FROM raw.patients
GROUP BY city_name
ORDER BY patients DESC;
