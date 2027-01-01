# BuildMate Data Engineering Pipeline

Implemented an end-to-end Bronze → Silver → Gold data pipeline using Microsoft Fabric and PySpark, with Gold tables served to Power BI through DirectLake.

Detailed implementation and task-wise explanations are available in the respective **Task 1–6 folders**.

### 1. Bronze – Raw Ingestion
Ingested four source datasets into Delta tables.

| Table | Rows |
|---|---:|
| bronze_customers | 602 |
| bronze_depots | 6 |
| bronze_rentals | 976 |
| bronze_billing | 787 |

Both June rental files contain **31 records each**.

### 2. Silver – Cleaning and Validation
Standardised values, handled duplicates, parsed dates and amounts, and separated invalid or unmatched records.

| Table | Rows |
|---|---:|
| silver_customers | 600 |
| silver_rentals | 942 |
| quarantine_rentals | 3 |
| silver_billing | 779 |
| unmatched_billing | 8 |

- `CUSTOMER_TYPE` standardised to 3 distinct values.
- `RENTAL_TYPE` standardised to 2 distinct values.
- A single-format date parse would have nulled 273 of 600 dates.
- A careless filter would have dropped 175 still-out rentals.
- Date and amount parse-failure assertions both passed with zero failures.

### 3. Gold – Star Schema
Built five analytical tables.

| Table | Rows |
|---|---:|
| gold_dim_customer | 600 |
| gold_dim_depot | 6 |
| gold_dim_date | 30 |
| gold_fact_rental | 942 |
| gold_fact_billing | 779 |

Validated rental status and reporting-window calculations:
- Rental duration is NULL for still-out rentals, with `is_returned = 0`.
- No `asset_days_in_window` value exceeds 30.

### 4. Analytics
Answered six business questions using Gold data, covering rental duration, fleet utilisation, revenue, rental mix, and currently-out machines.

### 5. Power BI
Created a report using the Gold semantic model with DirectLake, covering revenue by depot, utilisation by depot, and machines currently out.

### 6. Idempotency
Made the Silver rental build safe to rerun using `RENTAL_ID` to prevent duplicate processing and reintroduction of quarantined rentals. New files contribute only previously unprocessed rentals.

