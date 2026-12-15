# StayNest – Delta lake and lakehouse assignment

- Worked with time travel, restore and version. Also, Medallion layer and merge

- in first solution, added merge as a join to highlight the difference as by default it was also taking broadcast join

- in final solution, aligned the source DataFrame with the target schema by adding missing columns as NULL, ensuring schema compatibility before executing the Delta MERGE (upsert).

- optimize will combine small files into bigger one 

- zorder group related data based on the specified column to improve data skipping and query performance. since status would have low cardinility(less values), so it's not a good choice as there will be no data skipping. City has high cardinility and it's a good choice
