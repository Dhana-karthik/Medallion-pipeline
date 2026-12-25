select table_schema, table_name
from information_schema.tables
where table_name = 'sales';


USE CATALOG workspace;

CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;

CREATE VOLUME IF NOT EXISTS bronze.landing;

-- Step-1 =>  BRONZE LOAD process: 
CREATE TABLE IF NOT EXISTS workspace.bronze.sales;

COPY INTO bronze.sales
FROM '/Volumes/workspace/bronze/landing/sales/'
FILEFORMAT = CSV 
FORMAT_OPTIONS("header" ="true")
COPY_OPTIONS("mergeSchema" = "true");


select * from bronze.sales;

-- Step-2 => SILVER - Transform process: 
CREATE OR REPLACE TABLE silver.sales AS with typed as (
SELECT try_cast(Rank as int) as Rank, 
try_cast(Genre as string) as Genre,
try_cast(Publisher as string) as Publisher,
try_cast(Name as string) as Name,
try_cast(Platform as STRING) AS Platform,
try_cast(year as date) as year,
try_cast(NA_Sales as double) as NA_Sales, 
try_cast(EU_Sales as double) as EU_Sales, 
try_cast(JP_Sales as double) as JP_Sales, 
try_cast(Other_Sales as double) AS Other_Sales, 
try_cast(Global_Sales as double ) as Global_Sales

from workspace.bronze.sales
)
SELECT
   Rank, Year , Genre, Publisher, Name , Platform,
  coalesce(nullif(NA_Sales, 0), median(nullif(NA_Sales, 0)) OVER ()) AS NA_Sales,
  coalesce(nullif(EU_Sales, 0), median(nullif(EU_Sales, 0)) OVER ()) AS EU_Sales,
  coalesce(nullif(JP_Sales, 0), median(nullif(JP_Sales, 0)) OVER ()) AS JP_Sales,
  coalesce(nullif(Other_Sales, 0), median(nullif(Other_Sales, 0)) OVER ()) AS Other_Sales,
  coalesce(nullif(Global_Sales, 0), median(nullif(Global_Sales, 0)) OVER ()) AS Global_Sales
from typed;


select * from silver.sales;


-- Step-3 => GOLD - Aggregation process:
CREATE OR REPLACE TABLE gold.sales 
As SELECT Publisher, sum(NA_Sales) as NA_Sales, sum(EU_Sales) as EU_Sales, sum(JP_Sales) as JP_Sales, sum(Other_Sales) as Other_Sales
from silver.sales
group by Publisher;



select * from gold.sales;
