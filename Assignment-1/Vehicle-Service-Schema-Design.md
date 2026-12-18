# Vehicle Service & Repair Management: Schema Design (MySQL 8.4)

Files: [sql/01_schema.sql](sql/01_schema.sql) (CREATE TABLE), [sql/02_seed.sql](sql/02_seed.sql) (sample data), [sql/03_queries.sql](sql/03_queries.sql) (queries a to e, output in [queries_output.txt](queries_output.txt)), [constraints_rejected_output.txt](constraints_rejected_output.txt) and [not_enforced_output.txt](not_enforced_output.txt) (constraint tests).

## 1. ERD

![ERD](diagrams/erd.png)

`1` and `N` show how many rows of that table take part in the line. Yellow tables are join tables that turn a many-to-many (`M:N`) into two one-to-many lines.

| Type | Relationship | Stored as |
|------|--------------|-----------|
| One-to-one (optional) | booking – job | `jobs.booking_id`, UNIQUE, nullable (NULL = walk-in) |
| One-to-one (optional) | job – invoice | `invoices.job_id`, UNIQUE |
| One-to-many | customer – vehicle; branch – technician; customer / vehicle / branch – booking; customer / vehicle / branch – job; invoice – payment | foreign key on the "many" side |
| One-to-many (optional) | technician – service line | `job_services.technician_id`, nullable |
| Many-to-many | job – service | join table `job_services` |
| Many-to-many | job – part | join table `job_parts` (adds `quantity`) |

## 2. Data dictionary

All ids are `INT UNSIGNED AUTO_INCREMENT`. Money is `DECIMAL`, in PKR. NN = NOT NULL.

**customers**: `id` PK · `full_name` VARCHAR(100) NN · `phone` VARCHAR(20) NN · `email` VARCHAR(150) UQ, nullable · `address` VARCHAR(255) nullable · `is_active` BOOLEAN NN default 1 · `created_at` TIMESTAMP NN default now

**branches**: `id` PK · `name` VARCHAR(100) NN UQ · `address` VARCHAR(255) NN · `is_active` BOOLEAN NN default 1

**technicians**: `id` PK · `branch_id` FK→branches NN · `full_name` VARCHAR(100) NN · `phone` VARCHAR(20) NN · `email` UQ, nullable · `is_active` BOOLEAN NN default 1

**vehicles**: `id` PK · `customer_id` FK→customers NN (the owner) · `registration_number` VARCHAR(20) NN UQ · `make` VARCHAR(50) NN · `model` VARCHAR(50) NN · `manufacture_year` SMALLINT NN CHECK 1950–2100 · `is_active` BOOLEAN NN default 1

**services**: `id` PK · `service_code` VARCHAR(20) NN UQ · `name` VARCHAR(100) NN · `standard_price` DECIMAL(10,2) NN ≥ 0 (current price) · `is_active` BOOLEAN NN default 1

**parts**: `id` PK · `part_code` VARCHAR(30) NN UQ · `name` VARCHAR(100) NN · `unit_price` DECIMAL(10,2) NN ≥ 0 (current price) · `is_active` BOOLEAN NN default 1

**bookings**: `id` PK · `customer_id` FK NN · `vehicle_id` FK NN · `branch_id` FK→branches NN · `scheduled_at` DATETIME NN · `status` ENUM(scheduled, cancelled, attended) NN default scheduled · `created_at` TIMESTAMP NN default now

**jobs**: `id` PK · `booking_id` FK→bookings UQ, nullable · `customer_id` FK NN · `vehicle_id` FK NN · `branch_id` FK→branches NN · `status` ENUM(open, in_progress, completed, cancelled) NN default open · `opened_at` DATETIME NN default now · `completed_at` DATETIME nullable (set exactly when status = completed, and not before `opened_at`) · `notes` VARCHAR(500) nullable

**job_services**: PK (`job_id`, `service_id`) · `branch_id` FK NN · `technician_id` FK→technicians nullable · `unit_price` DECIMAL(10,2) NN ≥ 0 (price charged)

**job_parts**: PK (`job_id`, `part_id`) · `quantity` INT UNSIGNED NN > 0 · `unit_price` DECIMAL(10,2) NN ≥ 0 (price charged)

**invoices**: `id` PK · `job_id` FK→jobs NN UQ · `issued_at` DATETIME NN default now · `total_amount` DECIMAL(12,2) NN ≥ 0

**payments**: `id` PK · `invoice_id` FK→invoices NN · `amount` DECIMAL(12,2) NN > 0 · `method` ENUM(cash, card, bank_transfer) NN · `paid_at` DATETIME NN default now

**v_invoice_balances** (view): paid amount, outstanding and `unpaid` / `partially_paid` / `fully_paid` per invoice.

## 3. Key design decisions

1. **Join tables carry their own data.** `job_services` and `job_parts` hold the price charged, the quantity and the technician. Their composite primary keys mean a service or part appears once per job.
2. **"Vehicle belongs to the customer" uses a composite foreign key.** `bookings` and `jobs` reference `vehicles (id, customer_id)`, so Sara's car cannot be booked under Ali. A plain `CHECK` cannot look at another table. The same trick makes a job agree with its booking on customer, vehicle and branch, and keeps a technician in the job's branch.
3. **Historical prices.** The catalogue price is copied onto each job line when it is added. Changing a catalogue price later does not touch old jobs or invoices (tested: oil change 2000 → 2500, invoice 1 stays 4600).
4. **Payment status is derived** by a view, not stored, so it cannot disagree with the payments. `invoices.total_amount` is stored on purpose: it is the figure fixed when the invoice is issued.
5. **Statuses are ENUMs tied to timestamps** by `CHECK`. I added a `cancelled` job status so a job can be voided instead of deleted.
6. **Money is `DECIMAL`, never FLOAT.**

## 4. Normalization (up to 3NF)

- **1NF:** every column is a single value. Repeating things (services on a job, payments on an invoice) are rows, not lists.
- **2NF:** in the two join tables, `unit_price`, `quantity` and `technician_id` depend on the whole key (this service on this job). Names and codes live only in the catalogues.
- **3NF:** facts live in one place: customer details in `customers`, branch address in `branches`, vehicle details in `vehicles`.

Deliberate exceptions, all protected by foreign keys so they cannot drift:

| Column | Why it is kept |
|--------|----------------|
| `jobs.customer_id`, `bookings.customer_id` | Records who booked or was billed at that time, which can differ from the current owner. Also needed for the composite foreign key. |
| `job_services.branch_id` | Needed to check the technician works at the job's branch. |
| `job_services.unit_price`, `job_parts.unit_price` | The price at that time, not the current catalogue price. |
| `invoices.total_amount` | The frozen issued total. |

## 5. Indexes

Primary keys, unique keys and foreign keys are indexed automatically. I added indexes only for the main queries:

| Index | For |
|-------|-----|
| `jobs (vehicle_id, opened_at)` | query (a), service history |
| `jobs (branch_id, status, completed_at)` | query (d), completed jobs per branch per month. The query uses a date range, not `MONTH()`, so the index can be used |
| `job_services (technician_id, job_id)` | query (e), jobs of a technician |
| `bookings (branch_id, scheduled_at)` | a branch's schedule |
| `payments (invoice_id, paid_at)` | query (c), payments per invoice |
| `customers (phone)` | finding a customer by phone |

I did not measure speed-ups: with this few rows MySQL scans the tables whatever indexes exist.

## 6. Delete strategy

History is never deleted, only retired.

- Foreign keys are `RESTRICT` everywhere that matters. An **invoiced job cannot be deleted** (tested), nor can a customer, vehicle, branch or catalogue row that has history.
- `job_services` and `job_parts` **cascade** from `jobs`, so a job with no invoice can be deleted together with its lines (tested).
- Retire instead of delete: `is_active = 0` on people, branches, vehicles and catalogue rows; `cancelled` status on bookings and jobs.

## 7. Rules the database enforces, and rules it does not

**Enforced:** vehicle belongs to the customer; a booking leads to at most one job; a job matches its booking; a technician works at the job's branch; each service or part once per job; positive quantities and payments; non-negative prices; completion time matches status; one invoice per job; an invoiced job cannot be deleted; unique registration numbers, codes and emails. I ran 19 invalid statements and all 19 were rejected ([constraints_rejected_output.txt](constraints_rejected_output.txt)).

**Not enforced: needs application or transaction logic.** A `CHECK` sees only one row, so the database accepted all four of these in testing ([not_enforced_output.txt](not_enforced_output.txt)):

| Rule | What the application must do |
|------|------------------------------|
| Cancelled bookings cannot lead to jobs | In one transaction: lock the booking, check `status = 'scheduled'`, insert the job, set the booking to `attended`. |
| Total payments must not exceed the invoice total | Lock the invoice (`SELECT ... FOR UPDATE`), insert the payment only if `paid + amount <= total`. Tested: a 4000 payment inserts 0 rows, a 3000 payment inserts 1. |
| Only a completed job can be invoiced | Check the job status in the transaction that creates the invoice. |
| Invoice total equals the sum of its job lines | Compute it when issuing, and make an invoiced job's lines read-only. |

Also application-side: allowed status changes (for example `attended` never goes back to `scheduled`), and hiding rows where `is_active = 0`.

I chose not to use triggers: they hide logic from anyone reading the table definitions. They would be worth adding for the first and third rules if people often edit the database directly.

## 8. Sample data

3 customers, 3 vehicles, 2 branches, 3 technicians, 3 services, 2 parts, 3 bookings, 4 jobs, 3 invoices, 3 payments.

| Scenario | Data |
|----------|------|
| Example workflow | Ali's Corolla LEA-1234, Johar Town. Oil change 2,000 (Bilal) + brake inspection 1,000 (Kamran) + 2 oil filters at 800 = **4,600**. Paid 3,000 by card, then 1,600 in cash. |
| Cancelled booking | Booking 2: Sara's Civic, Johar Town. No job. |
| Walk-in job, unpaid invoice | Job 2: Sara's Civic at Gulberg, wheel alignment 1,500. Invoice has no payments. |
| Partially paid (extra) | Job 3: Usman's Cultus, 5,000 invoice, 2,000 paid. |
| In-progress job (extra) | Job 4: Ali, December, no invoice yet. |

## 9. Queries

| | Query | Result |
|--|-------|--------|
| (a) | Service history of LEA-1234 | Job 4 (in progress, 1,500) and job 1 (completed, 4,600), with services and parts |
| (b) | Services and parts of job 1 | Oil change 2,000, brake inspection 1,000, oil filter 2 × 800 |
| (c) | Invoice totals, paid, outstanding | Invoice 1 fully paid, invoice 2 unpaid (1,500 owed), invoice 3 partially paid (3,000 owed) |
| (d) | Completed jobs per branch, November 2026 | Gulberg 2, Johar Town 1 |
| (e) | Jobs of technician Imran Malik | Jobs 2 and 3 |

(a) uses subqueries for services, parts and totals, because joining both lists in one query would repeat rows and inflate the totals. (c) uses a `LEFT JOIN`, so an invoice with no payments still appears.
