USE autocare;

SELECT 'A. things the database accepts although the business forbids them' AS section;
START TRANSACTION;
INSERT INTO jobs (booking_id, customer_id, vehicle_id, branch_id) VALUES (2, 2, 2, 1);
SELECT 'A1 inserted a job for cancelled booking 2' AS result, COUNT(*) AS jobs_for_booking_2 FROM jobs WHERE booking_id = 2;
INSERT INTO payments (invoice_id, amount, method) VALUES (3, 9000, 'cash');
SELECT 'A2 overpayment accepted' AS result, total_amount, paid_amount, outstanding FROM v_invoice_balances WHERE invoice_id = 3;
INSERT INTO invoices (job_id, total_amount) VALUES (4, 1500);
SELECT 'A3 invoice for in-progress job 4' AS result, COUNT(*) AS invoices_for_job_4 FROM invoices WHERE job_id = 4;
INSERT INTO job_parts (job_id, part_id, quantity, unit_price) VALUES (1, 2, 1, 3500);
SELECT 'A4 invoice 1 total vs its lines' AS result, i.total_amount AS stored_total,
       (SELECT SUM(unit_price) FROM job_services WHERE job_id = 1) + (SELECT SUM(quantity*unit_price) FROM job_parts WHERE job_id = 1) AS lines_now
FROM invoices i WHERE i.id = 1;
ROLLBACK;

SELECT 'B. the pattern the application should use for the overpayment rule (lock the invoice, insert only if it fits)' AS section;
START TRANSACTION;
SELECT id, total_amount FROM invoices WHERE id = 3 FOR UPDATE;
INSERT INTO payments (invoice_id, amount, method)
SELECT 3, 4000.00, 'cash' FROM invoices i
WHERE i.id = 3
  AND i.total_amount >= COALESCE((SELECT SUM(amount) FROM payments WHERE invoice_id = 3), 0) + 4000.00;
SELECT ROW_COUNT() AS rows_inserted_for_4000__expect_0;
INSERT INTO payments (invoice_id, amount, method)
SELECT 3, 3000.00, 'bank_transfer' FROM invoices i
WHERE i.id = 3
  AND i.total_amount >= COALESCE((SELECT SUM(amount) FROM payments WHERE invoice_id = 3), 0) + 3000.00;
SELECT ROW_COUNT() AS rows_inserted_for_3000__expect_1;
SELECT invoice_id, total_amount, paid_amount, outstanding, payment_status FROM v_invoice_balances WHERE invoice_id = 3;
ROLLBACK;

SELECT 'C. deleting a job with NO invoice cascades to its lines (job 4 has one service line)' AS section;
START TRANSACTION;
DELETE FROM jobs WHERE id = 4;
SELECT (SELECT COUNT(*) FROM jobs WHERE id = 4) AS job_4_rows, (SELECT COUNT(*) FROM job_services WHERE job_id = 4) AS job_4_service_rows;
ROLLBACK;
SELECT 'after rollback job 4 exists again' AS result, COUNT(*) AS job_4_rows FROM jobs WHERE id = 4;
