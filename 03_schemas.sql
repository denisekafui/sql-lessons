/*
File: 03_schemas.sql
Purpose: practise schemas, tables and constraints for a shop.
*/

CREATE SCHEMA practice_area;
CREATE TABLE  practice_area.products(
    product_id INTEGER,
    product_name TEXT
);
SELECT product_id,product_name
FROM practice_area.products
ORDER BY product_id;
INSERT INTO practice_area.products(product_name,product_id)
VALUES
    ('Mug',1),
    ('Candle',2);


-- Problem: every product needs an ID.
ALTER TABLE practice_area.products
ALTER COLUMN product_name SET NOT NULL;
INSERT INTO practice_area.products (product_id, product_name)
VALUES (3, NULL);

-- Problem: new products may arrive with no stock.
-- If no quantity is given, store 0. Run once.
ALTER TABLE practice_area.products
ADD COLUMN stock_quantity INTEGER DEFAULT 0;

-- Test the default by leaving out stock_quantity. Run once
INSERT INTO practice_area.products (product_id, product_name)
VALUES (3, 'Notebook');

-- Check what was stored.
SELECT product_id, product_name, stock_quantity
FROM practice_area.products
ORDER BY product_id;

-- Problem: two products must not share an ID.
ALTER TABLE practice_area.products
ADD CONSTRAINT products_id_isunique UNIQUE (product_id);

-- Test: ID 1 already belongs to the Mug, so this should fail.
INSERT INTO practice_area.products (product_id, product_name)
VALUES (1, 'Plate');

-- Remove the extra rule; the primary key will enforce uniqueness.
ALTER TABLE practice_area.products
DROP CONSTRAINT products_id_isunique;

-- Problem: each product needs one official identifier.
ALTER TABLE practice_area.products
ADD CONSTRAINT products_pkey PRIMARY KEY (product_id);

-- Problem: stock must never be negative.
ALTER TABLE practice_area.products
ADD CONSTRAINT products_stock_quantity_check CHECK (stock_quantity >= 0);

-- Test: negative stock should be rejected.
INSERT INTO practice_area.products (product_id, product_name, stock_quantity)
VALUES (4, 'Pen', -5);

-- Problem: every sale must refer to a real product.
CREATE TABLE practice_area.order_items(
order_id INTEGER NOT NULL,
product_id INTEGER NOT NULL
REFERENCES practice_area.products (product_id),
quantity INTEGER  NOT NULL CHECK (quantity > 0)
);

-- Test 1: product 1 exists.
INSERT INTO practice_area.order_items (order_id, product_id, quantity)
VALUES (101, 1, 2);

-- Test 2: product 99 does not exist. hence gets an error
INSERT INTO practice_area.order_items (order_id, product_id, quantity)
VALUES (102, 99, 1);

-- Check which sales were actually saved.
SELECT order_id, product_id, quantity
FROM practice_area.order_items
ORDER BY order_id;

-- Problem: a product must appear only once on each order.
ALTER TABLE practice_area.order_items
ADD CONSTRAINT order_items_pkey PRIMARY KEY (order_id, product_id);

--problem: we are inserting into the order_items table
INSERT INTO practice_area.order_items (order_id, product_id, quantity)
VALUES (101,5,1),
 (101,2,1),
(102,1,3);

-- Test A: product 1 is already on order 101, so the key should block it.
INSERT INTO practice_area.order_items (order_id, product_id, quantity)
VALUES (101, 1, 5);

-- Test B: the same order can hold a different product.
INSERT INTO practice_area.order_items (order_id, product_id, quantity)
VALUES (101, 2, 1);

-- Test C: the same product can appear on a different order.
INSERT INTO practice_area.order_items (order_id, product_id, quantity)
VALUES (102, 1, 3);

-- Check which sales were saved.
SELECT order_id, product_id, quantity
FROM practice_area.order_items
ORDER BY order_id, product_id;

-- Problem: one scanner can't serve two patients at the same time.
CREATE TABLE practice_area.scanner_bookings (
    booking_id INTEGER PRIMARY KEY,
    booked_during TSRANGE NOT NULL,
    CONSTRAINT scanner_bookings_no_overlap
        EXCLUDE USING gist (booked_during WITH &&)
);

-- Booking 1: 9:00 to 10:00.
INSERT INTO practice_area.scanner_bookings (booking_id, booked_during)
VALUES (1, '[2027-01-05 09:00, 2027-01-05 10:00)');

SELECT booking_id, booked_during
FROM practice_area.scanner_bookings
ORDER BY booking_id;

-- Question: which of these bookings clash with 9:00 to 10:00?
SELECT
    '[2027-01-05 09:00, 2027-01-05 10:00)'::tsrange
        && '[2027-01-05 09:30, 2027-01-05 10:30)'::tsrange AS half_past_nine,
    '[2027-01-05 09:00, 2027-01-05 10:00)'::tsrange
        && '[2027-01-05 10:00, 2027-01-05 11:00)'::tsrange AS ten_oclock;