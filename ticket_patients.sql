/*
Ticket: clinic patient records
Problem: the front desk was saving incomplete and repeated patient records.
Solution: the patients table blocks repeated or missing IDs, missing names,
repeated phone numbers and negative ages. An omitted balance is stored as 0.
Tests: two valid patients and four bad records. Expected result: 2 rows.
Limits: phone, age and balance can be NULL, and balance can be negative.
*/

CREATE TABLE practice_area.patients
(
patient_id INTEGER PRIMARY KEY,
patient_name TEXT NOT NULL,
age INTEGER CHECK (age >= 0),
phone_number VARCHAR(20) UNIQUE,
consultation_balance NUMERIC(10,2) DEFAULT  0
);


-- 1. Add two valid patients (leaving out balance on the second to test DEFAULT 0)
INSERT INTO practice_area.patients (patient_id, patient_name, age, phone_number, consultation_balance)
VALUES (1, 'Ama Mensah', 28, '0244123456', 150.50);

INSERT INTO practice_area.patients (patient_id, patient_name, age, phone_number)
VALUES (2, 'Kwame Boateng', 35, '0509876543');

-- 2. Test 1: Repeated ID (Should fail: duplicate key value violates unique constraint)
INSERT INTO practice_area.patients (patient_id, patient_name, age, phone_number)
VALUES (1, 'Kofi Annan', 40, '0201112222');

-- 3. Test 2: Missing name (Should fail: null value in column "patient_name" violates not-null constraint)
INSERT INTO practice_area.patients (patient_id, patient_name, age, phone_number)
VALUES (3, NULL, 22, '0273334444');

-- 4. Test 3: Repeated phone number (Should fail: duplicate key value violates unique constraint)
INSERT INTO practice_area.patients (patient_id, patient_name, age, phone_number)
VALUES (4, 'Esi Owusu', 31, '0244123456');

-- 5. Test 4: Negative age (Should fail: new row violates check constraint)
INSERT INTO practice_area.patients (patient_id, patient_name, age, phone_number)
VALUES (5, 'Yaw Osei', -5, '0556667777');

-- 6. Verify final table (Should show exactly 2 rows, with Kwame's balance at 0.00)
SELECT * FROM practice_area.patients;

