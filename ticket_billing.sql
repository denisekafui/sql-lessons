-- Ticket: billing summary for the finance manager.

-- 1. Total billed, with repeated visits removed.
SELECT SUM(amount) AS total_billed
FROM (
    SELECT DISTINCT visit_id,
           NULLIF(TRIM(REPLACE(bill_amount, 'GHS', '')), '')::NUMERIC AS amount
    FROM raw.visits
) AS cleaned_bills;

-- 2. Total received.
SELECT SUM(amount_paid::NUMERIC) AS total_received
FROM raw.payments;

-- 3. Average payment, to 2 decimals.
SELECT ROUND(AVG(amount_paid::NUMERIC), 2) AS average_payment
FROM raw.payments;

/* Note: billed minus received may not equal what patients owe.
Bills include negative entries, 44 are blank, and payments
have not been matched to visits yet. */

-- Evidence: blank and negative bills, with repeats removed.
SELECT COUNT(*) FILTER (WHERE TRIM(bill_amount) = '') AS blank_bills,
       COUNT(*) FILTER (WHERE bill_amount LIKE '-%') AS negative_bills
FROM (
    SELECT DISTINCT visit_id, bill_amount
    FROM raw.visits
) AS unique_visits;