
USE crops;
exec bronze_fayez

go

create or alter procedure bronze_fayez as 
begin
declare @start datetime , @end datetime , @startt datetime ,@endt datetime;
begin try
print'<====================loading bronze layer==================>'
set @start = getdate();

print'load table:-----------++++++++++-------------'

set @startt = getdate()--1. Crop_production
TRUNCATE TABLE select* from bronze.Crop_production;
BULK INSERT bronze.Crop_production
FROM 'D:\project 2\archive (8)\Crop_production.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0d0a', TABLOCK);set @endt = getdate()

 PRINT 'LOAD DURATION : ' + CAST (DATEDIFF(SECOND , @startt , @endt) AS VARCHAR) + 'SECOND' ; 


print'load table:-----------++++++++++-------------'
set @startt = getdate()--2. crop_yield
TRUNCATE TABLE bronze.crop_yield;
BULK INSERT bronze.crop_yield
FROM 'D:\project 2\archive (8)\crop_yield.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0d0a', TABLOCK);set @endt = getdate()

 PRINT 'LOAD DURATION : ' + CAST (DATEDIFF(SECOND , @startt , @endt) AS VARCHAR) + 'SECOND' ; 


print'load table:-----------++++++++++-------------'
set @startt = getdate()--3. Data_after_rainfall
TRUNCATE TABLE bronze.Data_after_rainfall;
BULK INSERT bronze.Data_after_rainfall
FROM 'D:\project 2\archive (8)\Data_after_rainfall.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0d0a', TABLOCK);set @endt = getdate()

 PRINT 'LOAD DURATION : ' + CAST (DATEDIFF(SECOND , @startt , @endt) AS VARCHAR) + 'SECOND' ; 


print'load table:-----------++++++++++-------------'
set @startt = getdate()--4. Fertilizer
TRUNCATE TABLE bronze.Fertilizer;
BULK INSERT bronze.Fertilizer
FROM 'D:\project 2\archive (8)\Fertilizer.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0d0a', TABLOCK);set @endt = getdate()

 PRINT 'LOAD DURATION : ' + CAST (DATEDIFF(SECOND , @startt , @endt) AS VARCHAR) + 'SECOND' ; 


print'load table:-----------++++++++++-------------'
set @startt = getdate()--5. Final_Dataset_after_temperature
TRUNCATE TABLE bronze.Final_Dataset_after_temperature;
BULK INSERT bronze.Final_Dataset_after_temperature
FROM 'D:\project 2\archive (8)\Final_Dataset_after_temperature.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0d0a', TABLOCK);set @endt = getdate()

 PRINT 'LOAD DURATION : ' + CAST (DATEDIFF(SECOND , @startt , @endt) AS VARCHAR) + 'SECOND' ; 


print'load table:-----------++++++++++-------------'
set @startt = getdate()--6. final_rainfall
TRUNCATE TABLE bronze.final_rainfall;
BULK INSERT bronze.final_rainfall
FROM 'D:\project 2\archive (8)\final_rainfall.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0d0a', TABLOCK);set @endt = getdate()

 PRINT 'LOAD DURATION : ' + CAST (DATEDIFF(SECOND , @startt , @endt) AS VARCHAR) + 'SECOND' ; 


print'load table:-----------++++++++++-------------'
set @startt = getdate()--7. final_temperature
TRUNCATE TABLE bronze.final_temperature;
BULK INSERT bronze.final_temperature
FROM 'D:\project 2\archive (8)\final_temperature.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0d0a', TABLOCK);set @endt = getdate()

 PRINT 'LOAD DURATION : ' + CAST (DATEDIFF(SECOND , @startt , @endt) AS VARCHAR) + 'SECOND' ; 


print'load table:-----------++++++++++-------------'
set @startt = getdate()--8. rainfall_validation
TRUNCATE TABLE bronze.rainfall_validation;
BULK INSERT bronze.rainfall_validation
FROM 'D:\project 2\archive (8)\rainfall_validation.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0d0a', TABLOCK);set @endt = getdate()


 PRINT 'LOAD DURATION : ' + CAST (DATEDIFF(SECOND , @startt , @endt) AS VARCHAR) + 'SECOND' ; 


print'load table:-----------++++++++++-------------'
set @startt = getdate()--9. temperature
TRUNCATE TABLE bronze.temperature;
BULK INSERT bronze.temperature
FROM 'D:\project 2\archive (8)\temperature.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0d0a', TABLOCK);set @endt = getdate()

set @end = getdate()
 PRINT 'LOAD DURATION : ' + CAST (DATEDIFF(SECOND , @startt , @endt) AS VARCHAR) + 'SECOND' ; 

 PRINT'>>>>>THE LOAD DONE'
PRINT 'FULL LOAD DURATION' + CAST(DATEDIFF(SECOND, @start,@end)AS VARCHAR) + 'SECOND' ;
end try
 BEGIN CATCH
    PRINT '=========================================='
		PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
		PRINT 'Error Message' + ERROR_MESSAGE();
		PRINT 'Error Message' + CAST (ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error Message' + CAST (ERROR_STATE() AS NVARCHAR);
		PRINT '=========================================='
    END CATCH
end