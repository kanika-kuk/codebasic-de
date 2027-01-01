## Shared Capacity Discipline

- Fabric workloads such as Spark notebooks, pipelines, SQL queries and Power BI share the compute capacity assigned to the workspace. 
A resource-intensive Spark job can consume a large portion of the available Capacity Units (CUs), potentially slowing other workloads 
or causing throttling.

- To manage this, We can monitor CU utilization, concurrent workload activity, top resource-consuming jobs, report response times 
and throttling through the **Microsoft Fabric Capacity Metrics**, which is similar as **Amazon CloudWatch** and **Google Cloud Monitoring**. 
These will show all the metrics as a bar chart. We can also filter based on application and set alert to save the cost in case any of these are crossing the threshold. 

- We can also optimize expensive Spark transformations and avoid unnecessary repeated executions, especially during peak reporting activity.
