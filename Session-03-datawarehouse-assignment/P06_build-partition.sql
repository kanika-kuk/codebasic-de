--The FactTicketSales table was partitioned using DateKey through a partition function and partition scheme. 
--Partitioning improves query performance when queries filter on the partitioning column, particularly for large fact tables. 
--It also helps with data management operations such as archival and partition switching.

--The first query filters on DateKey, allowing SQL Server to eliminate irrelevant partitions through partition elimination. 
--Scanned: Row - 5292 out of 40000 and partition - 2 out of 4

--The second query filters on PassengerKey, which is not the partitioning column.
--Therefore, SQL Server cannot eliminate partitions based on that predicate and must examine all partitions 
--when no suitable alternative index is available.
--Scanned: Row - 40000(all) and partition - 4(all)

--screenshot for stats of both queries are attached on same path


--===================
--partition function
--===================
CREATE PARTITION FUNCTION pf_FactTicketSales_Date (INT)
AS RANGE RIGHT FOR VALUES
(
    20250101,
    20260101,
    20270101
);
GO

--===================
--partition scheme
--===================
CREATE PARTITION SCHEME ps_FactTicketSales_Date
AS PARTITION pf_FactTicketSales_Date
ALL TO ([PRIMARY]);
GO

--dropping existing index since only one can be created
ALTER TABLE dw.FactTicketSales
DROP CONSTRAINT [PK__FactTick__62364D0CC0B775C1];
GO

CREATE CLUSTERED INDEX IX_FactTicketSales_DateKey
ON dw.FactTicketSales (DateKey, FactTicketSalesKey)
ON ps_FactTicketSales_Date(DateKey);
GO

--=========================
--Query on Partition column
--=========================
SELECT *
FROM dw.FactTicketSales
WHERE DateKey >= 20260101
  AND DateKey < 20270101;
GO

--==============================
--Query on non-Partition column
--==============================
SELECT *
FROM dw.FactTicketSales
WHERE PassengerKey = 701607;
GO
