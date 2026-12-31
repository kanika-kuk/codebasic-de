# csv upload path - lh_buildmate -> Files -> raw -> billing, customer_master, depots, rentals -> all csv files respectively 
# base_path - using ABFS path here as "/lakehouse/default/Files/raw" path giving 400 bad request error due to OneLake authentication
# ABFSS path - Azure Blob File System Secure (s indicates secure TLS/HTTPS communication).

# inferSchema - false ensures Spark doesn't automatically convert dates, amounts or IDs into other data types.

# input_file_name() - captures the originating file, while regexp_extract() keeps just its filename.

# current_timestamp() - would give the current date and time for ingested at column

# The wildcard rentals/*.csv - reads all 31 CSV files in a single Spark read operation.

# overwrite - makes the notebook rerunnable without duplicating previous Bronze loads.

# Not removing the June 10 duplicate. That belongs to a later deduplication/data-quality step.

# splitting the whole process into multiple cells to make the debugging easy

# Acceptance criteria 1 - Total count
# Acceptance criteria 2 - Schema check and sameple for ingested_at and source_file
# Acceptance criteria 3 - Total count for 10 June rental file
