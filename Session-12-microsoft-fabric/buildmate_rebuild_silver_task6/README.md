### Idempotent Silver Rental Build

Implemented incremental rental processing using `RENTAL_ID` as the processing key. 
Bronze duplicates are removed, and left anti joins exclude records already present in Silver or quarantine. 
Newly validated records are appended to their respective Delta tables, preventing duplicate processing and reintroduction of quarantined rentals. 
Repeated executions leave existing counts unchanged, while newly arriving rental files contribute only previously unprocessed rentals.
