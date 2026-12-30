-- Problem: find which setup tables exist and are complete.
SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema IN ('raw', 'clean', 'reports');

-- What do patient records look like?
SELECT * FROM raw.patients
LIMIT 50;

-- What do visit records look like?
SELECT * FROM raw.visits
LIMIT 30;

-- How many ways are payment methods written?
SELECT  method
FROM raw.payments
ORDER BY method;