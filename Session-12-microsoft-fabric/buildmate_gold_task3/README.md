
# Gold Layer – Dimensional Modelling and Business-Ready Tables

## 1. Gold Layer Tables

The Gold layer contains dimension and fact tables designed to support business reporting and analytics.

### Dimension Tables

1. **gold_dim_customer**
   - Derived customer tenure in years.
   - Added tenure bands to categorise customers based on their tenure.

2. **gold_dim_depot**
   - Copied as-is from the previously cleaned Silver depot table.

3. **gold_dim_date**
   - Created a generic date dimension covering the month of June.
   - June was selected because the main fact tables contain June reporting data.

### Fact Tables

4. **gold_fact_billing**
   - Created from the previously matched billing records.
   - Retained the validated billing data for downstream revenue analysis.

5. **gold_fact_rental**
   - Added the following derived columns:
     - `rental_duration_days`: Calculates the rental duration in days.
     - `is_returned`: Indicates whether the rental has been completed (1) or is still ongoing (0).
     - `asset_days_in_window`: Captures rental days falling within the reporting window, preventing rentals from being counted beyond the reporting period.

## 2. Design Decisions

### Partitioning

The Gold fact table was intentionally not partitioned because the dataset is relatively small.

Partitioning could introduce unnecessary overhead and small files without delivering meaningful performance benefits at the current data volume.

### Rental Duration Handling

- `rental_duration_days` is set to **NULL** for ongoing rentals because the machine has not yet been returned and the final rental duration is not known.
- Assigning zero would incorrectly imply a completed rental with zero duration.
- `is_returned` is set to `0` for ongoing rentals and `1` for completed rentals.

## 3. Acceptance Criteria and Validation

The following checks were performed to validate the Gold layer:

### 1. Total Record Count
- Verified the total record count of the generated Gold tables.

### 2. Ongoing Rental Validation
- Confirmed that `rental_duration_days` is NULL for rentals where the machine is still out.
- Confirmed that `is_returned` is set to `0` for ongoing rentals.

### 3. Reporting Window Validation
- Verified that no `asset_days_in_window` value exceeds 30 days.
- Ensured that rental activity is restricted to the June reporting window.
