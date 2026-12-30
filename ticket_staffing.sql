-- Decision: how are visits spread across departments?
SELECT department, COUNT(DISTINCT visit_id) AS visits
FROM raw.visits
GROUP BY department
ORDER BY visits DESC;

-- Decision: how are visits spread across departments?
SELECT department, COUNT(DISTINCT visit_id) AS visits
FROM raw.visits
GROUP BY department
ORDER BY visits DESC;

-- Decision: who keeps coming back?
SELECT patient_id, COUNT(DISTINCT visit_id) AS visits
FROM raw.visits
WHERE patient_id <> '9999'
GROUP BY patient_id
HAVING COUNT(DISTINCT visit_id) < 5;

