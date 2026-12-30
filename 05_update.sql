-- Problem: Ama paid 50, so her balance must go down.
SELECT patient_id, patient_name, consultation_balance
FROM practice_area.patients
WHERE patient_id = 1;

--updating the patient table in the datatbase
UPDATE practice_area.patients 
SET consultation_balance = consultation_balance - 50
WHERE patient_id = 1
RETURNING patient_id, patient_name, consultation_balance;

-- Setup: add a fake record to practise on.
INSERT INTO practice_area.patients (patient_id, patient_name)
VALUES (99, 'Test Patient');

-- Check: which row will be removed?
SELECT patient_id, patient_name
FROM practice_area.patients
WHERE patient_id = 99;

-- Action: remove only the test record.
DELETE FROM practice_area.patients
WHERE patient_id = 99
RETURNING patient_id, patient_name;