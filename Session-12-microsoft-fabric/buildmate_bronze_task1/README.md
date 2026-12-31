# Bronze Layer – CSV Data Ingestion

## 1. Source Data Location

The source CSV files are stored in the `lh_buildmate` Lakehouse under the following paths:

```text
Files/
└── raw/
    ├── billing/
    ├── customer_master/
    ├── depots/
    └── rentals/
```

Each folder contains its respective CSV files.

## 2. Implementation Details

- **ABFSS Path:** Used the ABFSS (Azure Blob File System Secure) path to access Lakehouse files. The direct `/lakehouse/default/Files/raw` path resulted in a 400 Bad Request error due to OneLake authentication.

- **Schema Inference:** Set `inferSchema = false` to prevent Spark from automatically inferring and converting data types during ingestion. Source values are initially retained as strings for controlled downstream transformations.

- **Source File Tracking:** Used `input_file_name()` to capture the originating file path and `regexp_extract()` to extract only the filename into the `source_file` column.

- **Ingestion Timestamp:** Used `current_timestamp()` to populate the `ingested_at` column with the timestamp at which records are ingested.

- **Wildcard File Loading:** Used the `rentals/*.csv` wildcard to read all 31 rental CSV files in a single Spark read operation.

- **Overwrite Mode:** Used overwrite mode to make the notebook rerunnable without accumulating duplicate records from previous Bronze ingestion runs.

- **Duplicate Handling:** The duplicate rental record dated June 10 has intentionally been retained in the Bronze layer. Deduplication is deferred to a subsequent data-quality transformation step.

- **Notebook Structure:** Divided the ingestion process into multiple notebook cells to simplify execution, validation, and debugging.

## 3. Acceptance Criteria and Validation

The following checks were performed to validate the Bronze ingestion process:

### 1. Total Record Count
- Verified the total number of ingested records in the Bronze tables.

### 2. Schema and Metadata Validation
- Verified the schema of the ingested tables.
- Checked sample records to confirm that `ingested_at` and `source_file` columns were populated correctly.

### 3. June 10 Rental File Validation
- Verified the total record count for the June 10 rental file.
- Confirmed that the duplicate record was retained as part of the Bronze ingestion process for downstream deduplication.
