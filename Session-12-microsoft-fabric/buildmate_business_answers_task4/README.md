# Task 4 – Business Insights & Analytics

## 1. Implementation

Developed six Spark SQL queries using Gold dimension and fact tables to generate business insights.

Key implementation details:

- **Rental Analysis:** Extracted asset types from `asset_id` and calculated average duration for returned rentals only.
- **Fleet Utilisation:** Used `LEFT JOIN` and `COALESCE` to include depots with zero rental activity.
- **Revenue Analysis:** Aggregated billing data by payer type and joined billing, rentals and depot dimensions for depot-level revenue reporting.
- **Rental Mix:** Used window functions to calculate each rental type's percentage share of total rentals.
- **Fleet Availability:** Used `is_returned = 0` and distinct asset counts to identify machines currently out by depot.

## 2. Business interpretation for Rhea and Arun:

The **Hadapsar Depot** depot generates the highest overall revenue, making it the **biggest revenue contributor** across the depots. 
However, **Talegaon Depot** earns the most revenue per rental, indicating a **higher average revenue** contribution from each rental transaction. 
Currently, **175 machines are out on rent** across all depots, while the remaining machines are available on site. 

One important data-quality consideration is null safety in the Silver transformation: 
a careless **filter(~bad)** would have dropped records where the return-status check was NULL, incorrectly excluding machines that were still out. 
Using **filter(~coalesce(bad, False))** retains those records and ensures the currently-out count is accurate.

## 3. Data Quality & Null Safety

- Used `COALESCE` in the Silver-layer filter to retain records where the return-status validation evaluated to NULL.
- A careless `filter(~bad)` would have dropped 175 still-out rental records, potentially reducing the currently-out count to zero.

## 4. Acceptance Criteria

- All six queries returned the required columns with specified rounding.
- Depot-level revenue reconciled to approximately **₹5 crore**.
- Currently-out machine count reconciled with the Silver layer: **175 machines**.
- Stakeholder findings documented for Rhea and Arun.
