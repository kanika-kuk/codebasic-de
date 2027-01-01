## Shared Capacity Discipline

Fabric workloads such as Spark notebooks, pipelines, SQL queries and Power BI share the compute capacity assigned to the workspace. 
A resource-intensive Spark job can consume a large portion of the available Capacity Units (CUs), potentially slowing other workloads 
or causing throttling.

To manage this, It require to monitor CU utilisation, concurrent workload activity, top resource-consuming jobs, report response times 
and throttling through the **Capacity Metrics**. We can also optimize expensive Spark transformations 
and avoid unnecessary repeated executions, especially during peak reporting activity.
