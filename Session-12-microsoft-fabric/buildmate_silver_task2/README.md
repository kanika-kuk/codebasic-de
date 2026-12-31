# Silver Layer – Data Cleaning and Standardisation

## 1. Data Quality Checks

The following data-quality issues were identified in the source data:

1. **Duplicate Records:** Checked for duplicate records in the Customers and Rentals tables.
2. **Inconsistent Entries:** Identified inconsistent spellings and variations in categorical values.
3. **Inconsistent Date Formats:** Identified multiple date formats within the source date columns.

## 2. Data Cleaning and Transformations

The following transformations were applied before writing the cleaned data to the Silver layer:

1. **Duplicate Removal:** Removed duplicate records from the Customers and Rentals tables.
2. **Categorical Standardisation:**
   - Standardised `CUSTOMER_TYPE` into three values: `individual`, `contractor`, and `company`.
   - Standardised `RENTAL_TYPE` into two values: `standard` and `priority`.
3. **Date Standardisation:** Parsed and standardised inconsistent date formats into a consistent date representation.
4. **Amount and Payer Type Standardisation:**
   - Cleaned and standardised amount fields.
   - Standardised payer type values for consistency.
5. **Date Validation:** Removed inconsistent rental records where the check-in date was earlier than the check-out date.
6. **Billing Validation:** Separated valid (found) and unmatched (not found) bills for further validation.

## 3. Write Strategy

All cleaning and transformation steps were completed before writing the final datasets to the Silver tables.

This ensures that only transformed and validated data is persisted to the Silver layer.

## 4. Acceptance Criteria and Validation

The following checks were performed to validate the transformation process:

### 1. Total Record Count
- Verified the total record count after applying the cleaning and transformation steps.

### 2. Standardised Columns
- Validated the standardised values in `CUSTOMER_TYPE`, `RENTAL_TYPE`, and `PAYER_TYPE` columns.

### 3. Date Parsing and Null-Safety Validation
- Confirmed that a single-format date parse would have silently converted **273 out of 600 dates** into NULL values.
- Demonstrated that a careless filter would have dropped **175 rentals that were still out** due to NULL-handling behaviour.

### 4. Parse-Failure Assertions
- Verified that date and amount parsing failure assertions both passed with **zero parse failures**.
