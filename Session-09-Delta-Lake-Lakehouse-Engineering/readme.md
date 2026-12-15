# StayNest – Delta lake and lakehouse assignment

- Worked with time travel, restore and version. Also, Medallion layer and merge

- Added merge as a join to highlight the difference as by default it was also taking broadcast join

- Aligned the source DataFrame with the target schema by adding missing columns as NULL, ensuring schema compatibility before executing the Delta MERGE (upsert).
