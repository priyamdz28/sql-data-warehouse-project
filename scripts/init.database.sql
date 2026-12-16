--Script Description (Creating Database and Schemas)
/* Create a Database name DataWarehouse and drop any database of similar name
Create schemas Bronze, Silver and Gold*/


use master;
Go

-- Drop and recreate DataWarehouse database
IF EXISTS (Select 1 from sys.database where name= 'DataWarehouse')
  Begin
  Alter Database DataWarehouse Set Single User with Rollback immediate;
  Drop Database Datawarehouse;

  
-- Create Database 'DataWarehouse'
Create Database DataWarehouse;

Use DataWarehouse;
go

-- Create Schemas 
Create Schema Bronze;
go
Create Schema Silver;
go
Create Schema Gold;
