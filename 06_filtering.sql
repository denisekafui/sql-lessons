-- Decision: which patients need a payment follow-up?
SELECT patient_id, patient_name, phone_number, consultation_balance
FROM practice_area.patients
WHERE consultation_balance > 0;

--query for patients older than 30
SELECT patient_id, patient_name,age
FROM practice_area.patients 
WHERE age > 30;

-- Decision: which patients over 30 that owe money?
SELECT patient_id, patient_name, age, consultation_balance
FROM practice_area.patients
WHERE age > 30 AND consultation_balance > 0;

--Decision: query for  patients over 30 or patients who owe money
SELECT patient_id, patient_name, age, consultation_balance
FROM practice_area.patients
WHERE age > 30 OR consultation_balance > 0;

-- Decision: who belongs in the 30 to 40 age group?
SELECT patient_name, age
FROM practice_area.patients
WHERE age BETWEEN 30 AND 40;

-- Decision: retrieve the records requested by ID.
SELECT patient_id, patient_name
FROM practice_area.patients
WHERE patient_id IN (1, 2);

--Decision : query for  patients aged under 30 or over 40.
SELECT patient_id, patient_name
FROM practice_area.patients
WHERE age < 30 OR age > 40;

-- Decision: whom should we follow up first?
SELECT patient_name, consultation_balance
FROM practice_area.patients
ORDER BY consultation_balance DESC;

--Decision: query for  only patients who owe money,  sort by highest first
SELECT patient_name, consultation_balance
FROM practice_area.patients
WHERE consultation_balance > 0
ORDER BY consultation_balance  DESC;

-- Decision: who is the youngest patient?
SELECT patient_name, age
FROM practice_area.patients
ORDER BY age ASC
LIMIT 1;

-- Decision: whose contact details need completing?
SELECT patient_id, patient_name, phone_number
FROM practice_area.patients
WHERE phone_number IS NULL;

-- Decision: whose contact details does not  need completing?
SELECT patient_id, patient_name, phone_number
FROM practice_area.patients
WHERE phone_number IS NOT  NULL;

-- Problem: find a patient when we only know how the name starts.
SELECT patient_id, patient_name
FROM practice_area.patients
WHERE patient_name LIKE 'Am%';

