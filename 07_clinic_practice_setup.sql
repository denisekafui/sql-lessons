/*
File: 07_clinic_practice_setup.sql
Purpose: build a larger, messy, MADE-UP clinic dataset for practice.

Before running: create the database clinic_practice and connect to it.
    CREATE DATABASE clinic_practice;
Then run this whole file ONCE.
*/

-- Stop if this is the wrong database, so sql_course stays untouched.
DO $$
BEGIN
    IF current_database() <> 'clinic_practice' THEN
        RAISE EXCEPTION 'Connect to clinic_practice first.';
    END IF;
END $$;

-- Three drawers: untouched data, corrected data, finished results.
CREATE SCHEMA raw;
CREATE SCHEMA clean;
CREATE SCHEMA reports;

-- Raw columns are TEXT on purpose, so bad values can get in.
CREATE TABLE raw.patients (
    patient_id TEXT, patient_name TEXT, sex TEXT,
    age TEXT, city TEXT, phone_number TEXT
);
SELECT * FROM raw.patients
LIMIT 12;

SELECT * FROM raw.visits
LIMIT 12;

SELECT * FROM raw.payments
LIMIT 12;

CREATE TABLE raw.visits (
    visit_id TEXT, patient_id TEXT, visit_date TEXT,
    department TEXT, bill_amount TEXT
);

SELECT department FROM raw.visits;
CREATE TABLE raw.payments (
    payment_id TEXT, visit_id TEXT, amount_paid TEXT, method TEXT
);

-- 600 patients, with blanks, odd spacing, odd case and impossible ages.
INSERT INTO raw.patients
SELECT n::TEXT,
       CASE WHEN n % 41 = 0 THEN '  ' || UPPER(full_name) || ' '
            WHEN n % 29 = 0 THEN LOWER(full_name)
            ELSE full_name END,
       (ARRAY['F','M','Female','male','f','M '])[1 + n % 6],
       CASE WHEN n % 53 = 0 THEN NULL
            WHEN n % 97 = 0 THEN '-4'
            WHEN n % 101 = 0 THEN '230'
            ELSE (1 + (n * 37) % 88)::TEXT END,
       (ARRAY['Accra','accra ','Kumasi','KUMASI','Tamale','Takoradi','Cape Coast'])[1 + (n * 3) % 7],
       CASE WHEN n % 31 = 0 THEN NULL
            WHEN n % 47 = 0 THEN ''
            ELSE '024' || LPAD(n::TEXT, 7, '0') END
FROM (
    SELECT n,
           (ARRAY['Ama','Kwame','Esi','Kofi','Akosua','Yaw','Abena','Kojo','Efua','Kwesi','Adwoa','Fiifi'])[1 + n % 12]
           || ' ' ||
           (ARRAY['Mensah','Boateng','Owusu','Osei','Asante','Appiah','Addo','Ofori','Agyeman','Tetteh','Quaye'])[1 + (n * 7) % 11]
           AS full_name
    FROM generate_series(1, 600) AS n
) AS people;

-- 3,000 visits over 2026, with mixed date formats and messy departments.
INSERT INTO raw.visits
SELECT (1000 + n)::TEXT,
       CASE WHEN n % 211 = 0 THEN '9999'          -- patient who doesn't exist
            ELSE (1 + (n * 17) % 600)::TEXT END,
       CASE WHEN n % 13 = 0 THEN TO_CHAR(d, 'DD/MM/YYYY')
            WHEN n % 89 = 0 THEN NULL
            ELSE TO_CHAR(d, 'YYYY-MM-DD') END,
       (ARRAY['Outpatient','outpatient','Laboratory','Lab','Pharmacy','Maternity','Dental',' Dental'])[1 + (n * 5 + n / 7) % 8],
       CASE WHEN n % 157 = 0 THEN '-50'
            WHEN n % 67 = 0 THEN ''
            WHEN n % 19 = 0 THEN 'GHS ' || (40 + (n * 23) % 460)
            ELSE (40 + (n * 23) % 460)::TEXT END
FROM (
    SELECT n, DATE '2026-01-01' + ((n * 11) % 360) AS d
    FROM generate_series(1, 3000) AS n
) AS visits;

-- Payments: some visits are fully paid, some partly, some not at all.
INSERT INTO raw.payments
SELECT (5000 + n)::TEXT,
       (1000 + n)::TEXT,
       CASE WHEN n % 3 = 0 THEN ((40 + (n * 23) % 460) / 2)::TEXT
            ELSE (40 + (n * 23) % 460)::TEXT END,
       (ARRAY['Cash','cash','MoMo','Mobile Money','Card','Insurance'])[1 + n % 6]
FROM generate_series(1, 3000) AS n
WHERE n % 5 <> 0;

-- Repeated rows, as if the front desk saved them twice.
INSERT INTO raw.patients
SELECT * FROM raw.patients WHERE patient_id::INTEGER % 40 = 0;

INSERT INTO raw.visits
SELECT * FROM raw.visits WHERE visit_id::INTEGER % 75 = 0;

-- Check the row counts.
SELECT 'patients' AS table_name, COUNT(*) AS row_count FROM raw.patients
UNION ALL
SELECT 'visits', COUNT(*) FROM raw.visits
UNION ALL
SELECT 'payments', COUNT(*) FROM raw.payments;


-- Problem: tables can exist but still be empty or incomplete.
SELECT 'patients' AS table_name, COUNT(*) AS row_count FROM raw.patients
UNION ALL
SELECT 'visits', COUNT(*) FROM raw.visits
UNION ALL
SELECT 'payments', COUNT(*) FROM raw.payments;