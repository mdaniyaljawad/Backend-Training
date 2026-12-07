USE autocare;

-- a)
SELECT j.id AS job_id, j.opened_at, j.status, b.name AS branch,
       (SELECT GROUP_CONCAT(s.name ORDER BY s.name SEPARATOR ', ')
          FROM job_services js JOIN services s ON s.id = js.service_id WHERE js.job_id = j.id) AS services,
       (SELECT GROUP_CONCAT(CONCAT(p.name, ' x', jp.quantity) ORDER BY p.name SEPARATOR ', ')
          FROM job_parts jp JOIN parts p ON p.id = jp.part_id WHERE jp.job_id = j.id)          AS parts,
       COALESCE((SELECT SUM(unit_price) FROM job_services WHERE job_id = j.id), 0)
     + COALESCE((SELECT SUM(quantity * unit_price) FROM job_parts WHERE job_id = j.id), 0)     AS job_total
FROM vehicles v
JOIN jobs j     ON j.vehicle_id = v.id
JOIN branches b ON b.id = j.branch_id
WHERE v.registration_number = 'LEA-1234'
ORDER BY j.opened_at DESC;

-- b)
SELECT 'service' AS kind, s.name AS item, 1 AS quantity, js.unit_price, js.unit_price AS line_total,
       t.full_name AS technician
FROM job_services js
JOIN services s          ON s.id = js.service_id
LEFT JOIN technicians t  ON t.id = js.technician_id
WHERE js.job_id = 1
UNION ALL
SELECT 'part', p.name, jp.quantity, jp.unit_price, jp.quantity * jp.unit_price, NULL
FROM job_parts jp JOIN parts p ON p.id = jp.part_id
WHERE jp.job_id = 1;

-- c)
SELECT vb.invoice_id, c.full_name AS customer, v.registration_number,
       vb.total_amount, vb.paid_amount, vb.outstanding, vb.payment_status
FROM v_invoice_balances vb
JOIN jobs j      ON j.id = vb.job_id
JOIN customers c ON c.id = j.customer_id
JOIN vehicles v  ON v.id = j.vehicle_id
ORDER BY vb.invoice_id;

-- d)
SELECT b.name AS branch, COUNT(j.id) AS completed_jobs
FROM branches b
LEFT JOIN jobs j ON j.branch_id = b.id
               AND j.status = 'completed'
               AND j.completed_at >= '2026-11-01' AND j.completed_at < '2026-12-01'
GROUP BY b.id, b.name
ORDER BY b.name;

-- e)
SELECT t.full_name AS technician, j.id AS job_id, j.status, v.registration_number,
       GROUP_CONCAT(s.name ORDER BY s.name SEPARATOR ', ') AS his_services
FROM technicians t
JOIN job_services js ON js.technician_id = t.id
JOIN jobs j          ON j.id = js.job_id
JOIN vehicles v      ON v.id = j.vehicle_id
JOIN services s      ON s.id = js.service_id
WHERE t.full_name = 'Imran Malik'
GROUP BY t.id, t.full_name, j.id, j.status, v.registration_number
ORDER BY j.id;

SELECT i.id AS invoice_id, i.total_amount AS stored_total,
       COALESCE((SELECT SUM(unit_price) FROM job_services WHERE job_id = i.job_id), 0)
     + COALESCE((SELECT SUM(quantity * unit_price) FROM job_parts WHERE job_id = i.job_id), 0) AS recomputed_total
FROM invoices i;

UPDATE services SET standard_price = 2500.00 WHERE service_code = 'OIL';
UPDATE parts    SET unit_price     = 950.00  WHERE part_code = 'OILF-01';
SELECT s.name, s.standard_price AS catalogue_price_now, js.unit_price AS charged_on_job_1
FROM job_services js JOIN services s ON s.id = js.service_id WHERE js.job_id = 1 AND s.service_code = 'OIL';
SELECT vb.invoice_id, vb.total_amount AS invoice_1_total_after_price_change, vb.payment_status
FROM v_invoice_balances vb WHERE vb.invoice_id = 1;
UPDATE services SET standard_price = 2000.00 WHERE service_code = 'OIL';
UPDATE parts    SET unit_price     = 800.00  WHERE part_code = 'OILF-01';
