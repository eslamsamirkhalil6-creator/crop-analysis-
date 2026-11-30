

IF DB_ID(N'crops') is not null 
begin
alter database crops set single_user with rollback immediate ;
drop database crops;
end
go

create database crops

go
USE crops;
GO

-- 1. schema: bronze
IF SCHEMA_ID(N'bronze') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA bronze;');
    PRINT N'Schema [bronze] created.';
END
ELSE
BEGIN
    PRINT N'Schema [bronze] already exists.';
END
GO

-- 2. schema: silver
IF SCHEMA_ID(N'silver') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA silver;');
    PRINT N'Schema [silver] created.';
END
ELSE
BEGIN
    PRINT N'Schema [silver] already exists.';
END
GO

-- 3. schema: gold
IF SCHEMA_ID(N'gold') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA gold;');
    PRINT N'Schema [gold] created.';
END
ELSE
BEGIN
    PRINT N'Schema [gold] already exists.';
END
GO