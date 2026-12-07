USE autocare;

INSERT INTO branches (name, address) VALUES
 ('Johar Town', 'Block G, Johar Town, Lahore'),
 ('Gulberg',    'Main Boulevard, Gulberg III, Lahore');

INSERT INTO technicians (branch_id, full_name, phone, email) VALUES
 (1, 'Bilal Ahmed',  '0300-1111111', 'bilal@autocare.example'),
 (1, 'Kamran Shah',  '0300-2222222', 'kamran@autocare.example'),
 (2, 'Imran Malik',  '0300-3333333', 'imran@autocare.example');

INSERT INTO customers (full_name, phone, email) VALUES
 ('Ali Raza',     '0321-1000001', 'ali@example.com'),
 ('Sara Khan',    '0321-1000002', 'sara@example.com'),
 ('Usman Tariq',  '0321-1000003', NULL);

INSERT INTO vehicles (customer_id, registration_number, make, model, manufacture_year) VALUES
 (1, 'LEA-1234', 'Toyota', 'Corolla', 2018),
 (2, 'LEB-5678', 'Honda',  'Civic',   2020),
 (3, 'LEC-9012', 'Suzuki', 'Cultus',  2019);

INSERT INTO services (service_code, name, standard_price) VALUES
 ('OIL',    'Oil change',        2000.00),
 ('ALIGN',  'Wheel alignment',   1500.00),
 ('BRAKE',  'Brake inspection',  1000.00);

INSERT INTO parts (part_code, name, unit_price) VALUES
 ('OILF-01', 'Oil filter',     800.00),
 ('BPAD-01', 'Brake pad set', 3500.00);

INSERT INTO bookings (id, customer_id, vehicle_id, branch_id, scheduled_at, status)
VALUES (1, 1, 1, 1, '2026-11-10 10:00:00', 'scheduled');

START TRANSACTION;
INSERT INTO jobs (id, booking_id, customer_id, vehicle_id, branch_id, status, opened_at)
VALUES (1, 1, 1, 1, 1, 'in_progress', '2026-11-10 10:15:00');
UPDATE bookings SET status = 'attended' WHERE id = 1;
COMMIT;

INSERT INTO job_services (job_id, service_id, branch_id, technician_id, unit_price)
SELECT 1, s.id, 1, t.id, s.standard_price
FROM services s JOIN technicians t ON t.full_name = 'Bilal Ahmed'  WHERE s.service_code = 'OIL';
INSERT INTO job_services (job_id, service_id, branch_id, technician_id, unit_price)
SELECT 1, s.id, 1, t.id, s.standard_price
FROM services s JOIN technicians t ON t.full_name = 'Kamran Shah'  WHERE s.service_code = 'BRAKE';
INSERT INTO job_parts (job_id, part_id, quantity, unit_price)
SELECT 1, p.id, 2, p.unit_price FROM parts p WHERE p.part_code = 'OILF-01';

UPDATE jobs SET status = 'completed', completed_at = '2026-11-10 13:00:00' WHERE id = 1;

INSERT INTO invoices (id, job_id, issued_at, total_amount)
SELECT 1, 1, '2026-11-10 13:10:00',
       (SELECT SUM(unit_price) FROM job_services WHERE job_id = 1)
     + (SELECT SUM(quantity * unit_price) FROM job_parts WHERE job_id = 1);

INSERT INTO payments (invoice_id, amount, method, paid_at) VALUES
 (1, 3000.00, 'card', '2026-11-10 13:15:00'),
 (1, 1600.00, 'cash', '2026-11-17 16:30:00');

INSERT INTO bookings (id, customer_id, vehicle_id, branch_id, scheduled_at, status)
VALUES (2, 2, 2, 1, '2026-11-12 09:00:00', 'cancelled');

INSERT INTO jobs (id, booking_id, customer_id, vehicle_id, branch_id, status, opened_at)
VALUES (2, NULL, 2, 2, 2, 'in_progress', '2026-11-14 10:00:00');
INSERT INTO job_services (job_id, service_id, branch_id, technician_id, unit_price)
SELECT 2, s.id, 2, t.id, s.standard_price
FROM services s JOIN technicians t ON t.full_name = 'Imran Malik' WHERE s.service_code = 'ALIGN';
UPDATE jobs SET status = 'completed', completed_at = '2026-11-14 11:30:00' WHERE id = 2;
INSERT INTO invoices (id, job_id, issued_at, total_amount)
VALUES (2, 2, '2026-11-14 11:40:00', 1500.00);

INSERT INTO bookings (id, customer_id, vehicle_id, branch_id, scheduled_at, status)
VALUES (3, 3, 3, 2, '2026-11-20 14:00:00', 'attended');
INSERT INTO jobs (id, booking_id, customer_id, vehicle_id, branch_id, status, opened_at)
VALUES (3, 3, 3, 3, 2, 'in_progress', '2026-11-20 14:05:00');
INSERT INTO job_services (job_id, service_id, branch_id, technician_id, unit_price)
SELECT 3, s.id, 2, t.id, s.standard_price
FROM services s JOIN technicians t ON t.full_name = 'Imran Malik' WHERE s.service_code = 'ALIGN';
INSERT INTO job_parts (job_id, part_id, quantity, unit_price)
SELECT 3, p.id, 1, p.unit_price FROM parts p WHERE p.part_code = 'BPAD-01';
UPDATE jobs SET status = 'completed', completed_at = '2026-11-20 17:00:00' WHERE id = 3;
INSERT INTO invoices (id, job_id, issued_at, total_amount)
VALUES (3, 3, '2026-11-20 17:10:00', 5000.00);
INSERT INTO payments (invoice_id, amount, method, paid_at) VALUES
 (3, 2000.00, 'cash', '2026-11-20 17:15:00');

INSERT INTO jobs (id, booking_id, customer_id, vehicle_id, branch_id, status, opened_at)
VALUES (4, NULL, 1, 1, 1, 'in_progress', '2026-12-05 09:30:00');
INSERT INTO job_services (job_id, service_id, branch_id, technician_id, unit_price)
SELECT 4, s.id, 1, t.id, s.standard_price
FROM services s JOIN technicians t ON t.full_name = 'Bilal Ahmed' WHERE s.service_code = 'ALIGN';
