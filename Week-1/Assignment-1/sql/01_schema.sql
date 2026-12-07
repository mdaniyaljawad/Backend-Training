DROP DATABASE IF EXISTS autocare;
CREATE DATABASE autocare CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE autocare;

CREATE TABLE customers (
    id          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    full_name   VARCHAR(100)  NOT NULL,
    phone       VARCHAR(20)   NOT NULL,
    email       VARCHAR(150)  NULL,
    address     VARCHAR(255)  NULL,
    is_active   BOOLEAN       NOT NULL DEFAULT 1,
    created_at  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_customers_email (email),
    KEY idx_customers_phone (phone),
    CONSTRAINT ck_customers_name  CHECK (CHAR_LENGTH(TRIM(full_name)) > 0),
    CONSTRAINT ck_customers_phone CHECK (phone REGEXP '^[+0-9][0-9 -]{6,19}$')
) ENGINE=InnoDB;

CREATE TABLE branches (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name       VARCHAR(100) NOT NULL,
    address    VARCHAR(255) NOT NULL,
    is_active  BOOLEAN      NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY uq_branches_name (name)
) ENGINE=InnoDB;

CREATE TABLE technicians (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    branch_id  INT UNSIGNED NOT NULL,
    full_name  VARCHAR(100) NOT NULL,
    phone      VARCHAR(20)  NOT NULL,
    email      VARCHAR(150) NULL,
    is_active  BOOLEAN      NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY uq_technicians_email (email),
    UNIQUE KEY uq_technicians_id_branch (id, branch_id),
    CONSTRAINT fk_technicians_branch FOREIGN KEY (branch_id) REFERENCES branches (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE vehicles (
    id                  INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    customer_id         INT UNSIGNED  NOT NULL,
    registration_number VARCHAR(20)   NOT NULL,
    make                VARCHAR(50)   NOT NULL,
    model               VARCHAR(50)   NOT NULL,
    manufacture_year    SMALLINT      NOT NULL,
    is_active           BOOLEAN       NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY uq_vehicles_registration (registration_number),
    UNIQUE KEY uq_vehicles_id_customer (id, customer_id),
    KEY idx_vehicles_customer (customer_id),
    CONSTRAINT fk_vehicles_customer FOREIGN KEY (customer_id) REFERENCES customers (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_vehicles_year CHECK (manufacture_year BETWEEN 1950 AND 2100)
) ENGINE=InnoDB;

CREATE TABLE services (
    id              INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    service_code    VARCHAR(20)   NOT NULL,
    name            VARCHAR(100)  NOT NULL,
    standard_price  DECIMAL(10,2) NOT NULL,
    is_active       BOOLEAN       NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY uq_services_code (service_code),
    CONSTRAINT ck_services_price CHECK (standard_price >= 0)
) ENGINE=InnoDB;

CREATE TABLE parts (
    id          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    part_code   VARCHAR(30)   NOT NULL,
    name        VARCHAR(100)  NOT NULL,
    unit_price  DECIMAL(10,2) NOT NULL,
    is_active   BOOLEAN       NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY uq_parts_code (part_code),
    CONSTRAINT ck_parts_price CHECK (unit_price >= 0)
) ENGINE=InnoDB;

CREATE TABLE bookings (
    id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
    customer_id   INT UNSIGNED NOT NULL,
    vehicle_id    INT UNSIGNED NOT NULL,
    branch_id     INT UNSIGNED NOT NULL,
    scheduled_at  DATETIME     NOT NULL,
    status        ENUM('scheduled','cancelled','attended') NOT NULL DEFAULT 'scheduled',
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_bookings_ref (id, customer_id, vehicle_id, branch_id),
    KEY idx_bookings_branch_time (branch_id, scheduled_at),
    CONSTRAINT fk_bookings_vehicle_owner FOREIGN KEY (vehicle_id, customer_id)
        REFERENCES vehicles (id, customer_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_bookings_customer FOREIGN KEY (customer_id) REFERENCES customers (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_bookings_branch FOREIGN KEY (branch_id) REFERENCES branches (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE jobs (
    id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
    booking_id    INT UNSIGNED NULL,
    customer_id   INT UNSIGNED NOT NULL,
    vehicle_id    INT UNSIGNED NOT NULL,
    branch_id     INT UNSIGNED NOT NULL,
    status        ENUM('open','in_progress','completed','cancelled') NOT NULL DEFAULT 'open',
    opened_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at  DATETIME     NULL,
    notes         VARCHAR(500) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_jobs_booking (booking_id),
    UNIQUE KEY uq_jobs_id_branch (id, branch_id),
    KEY idx_jobs_vehicle_opened (vehicle_id, opened_at),
    KEY idx_jobs_branch_status_completed (branch_id, status, completed_at),
    CONSTRAINT fk_jobs_vehicle_owner FOREIGN KEY (vehicle_id, customer_id)
        REFERENCES vehicles (id, customer_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_jobs_booking FOREIGN KEY (booking_id, customer_id, vehicle_id, branch_id)
        REFERENCES bookings (id, customer_id, vehicle_id, branch_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_jobs_customer FOREIGN KEY (customer_id) REFERENCES customers (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_jobs_branch FOREIGN KEY (branch_id) REFERENCES branches (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_jobs_completion CHECK ((status = 'completed') = (completed_at IS NOT NULL)),
    CONSTRAINT ck_jobs_time_order CHECK (completed_at IS NULL OR completed_at >= opened_at)
) ENGINE=InnoDB;

CREATE TABLE job_services (
    job_id         INT UNSIGNED  NOT NULL,
    service_id     INT UNSIGNED  NOT NULL,
    branch_id      INT UNSIGNED  NOT NULL,
    technician_id  INT UNSIGNED  NULL,
    unit_price     DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (job_id, service_id),
    KEY idx_job_services_service (service_id),
    KEY idx_job_services_technician (technician_id, job_id),
    CONSTRAINT fk_job_services_job FOREIGN KEY (job_id, branch_id) REFERENCES jobs (id, branch_id)
        ON UPDATE RESTRICT ON DELETE CASCADE,
    CONSTRAINT fk_job_services_service FOREIGN KEY (service_id) REFERENCES services (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_job_services_technician FOREIGN KEY (technician_id, branch_id)
        REFERENCES technicians (id, branch_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_job_services_price CHECK (unit_price >= 0)
) ENGINE=InnoDB;

CREATE TABLE job_parts (
    job_id      INT UNSIGNED  NOT NULL,
    part_id     INT UNSIGNED  NOT NULL,
    quantity    INT UNSIGNED  NOT NULL,
    unit_price  DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (job_id, part_id),
    KEY idx_job_parts_part (part_id),
    CONSTRAINT fk_job_parts_job FOREIGN KEY (job_id) REFERENCES jobs (id)
        ON UPDATE RESTRICT ON DELETE CASCADE,
    CONSTRAINT fk_job_parts_part FOREIGN KEY (part_id) REFERENCES parts (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_job_parts_qty   CHECK (quantity > 0),
    CONSTRAINT ck_job_parts_price CHECK (unit_price >= 0)
) ENGINE=InnoDB;

CREATE TABLE invoices (
    id            INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    job_id        INT UNSIGNED  NOT NULL,
    issued_at     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount  DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_invoices_job (job_id),
    CONSTRAINT fk_invoices_job FOREIGN KEY (job_id) REFERENCES jobs (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_invoices_total CHECK (total_amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE payments (
    id          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    invoice_id  INT UNSIGNED  NOT NULL,
    amount      DECIMAL(12,2) NOT NULL,
    method      ENUM('cash','card','bank_transfer') NOT NULL,
    paid_at     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_payments_invoice_paid (invoice_id, paid_at),
    CONSTRAINT fk_payments_invoice FOREIGN KEY (invoice_id) REFERENCES invoices (id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_payments_amount CHECK (amount > 0)
) ENGINE=InnoDB;

CREATE VIEW v_invoice_balances AS
SELECT i.id AS invoice_id,
       i.job_id,
       i.total_amount,
       COALESCE(SUM(p.amount), 0)                       AS paid_amount,
       i.total_amount - COALESCE(SUM(p.amount), 0)      AS outstanding,
       CASE
           WHEN COALESCE(SUM(p.amount), 0) = 0              THEN 'unpaid'
           WHEN COALESCE(SUM(p.amount), 0) < i.total_amount THEN 'partially_paid'
           ELSE 'fully_paid'
       END                                              AS payment_status
FROM invoices i
LEFT JOIN payments p ON p.invoice_id = i.id
GROUP BY i.id, i.job_id, i.total_amount;
