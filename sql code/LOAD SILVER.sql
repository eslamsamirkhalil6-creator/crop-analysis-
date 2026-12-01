USE crops;
GO

CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE 
        @batch_start_time DATETIME,
        @batch_end_time  DATETIME,
        @table_start_time DATETIME,
        @table_end_time  DATETIME;

    BEGIN TRY
        SET @batch_start_time = GETDATE();

        PRINT '================================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================================';
        PRINT '------------------------------------------------';
        PRINT 'Loading Crop & Climate Tables';
        PRINT '------------------------------------------------';

        -- 1. silver.Crop_production
        SET @table_start_time = GETDATE();
        PRINT '------------------------------------------------';
        PRINT 'Table: silver.Crop_production';
        PRINT '------------------------------------------------';
        PRINT '>> Truncating Table: silver.Crop_production';
        TRUNCATE TABLE silver.Crop_production;

        PRINT '>> Inserting Data Into: silver.Crop_production';
        INSERT INTO silver.Crop_production (
            State_Name,
            Crop_Type,
            Crop,
            N,
            P,
            K,
            pH,
            rainfall,
            temperature,
            Area_in_hectares,
            Production_in_tons,
            Yield_ton_per_hec
        )
        SELECT 
            LOWER(NULLIF(TRIM(State_Name), '')) AS State_Name,
            LOWER(NULLIF(TRIM(Crop_Type), '')) AS Crop_Type,
            LOWER(NULLIF(TRIM(Crop), '')) AS Crop,
            TRY_CAST(TRIM(N) AS INT) AS N,
            TRY_CAST(TRIM(P) AS INT) AS P,
            TRY_CAST(TRIM(K) AS INT) AS K,
            TRY_CAST(TRIM(pH) AS DECIMAL(12, 6)) AS pH,
            TRY_CAST(TRIM(rainfall) AS DECIMAL(12, 6)) AS rainfall,
            TRY_CAST(TRIM(temperature) AS DECIMAL(12, 6)) AS temperature,
            TRY_CAST(TRIM(Area_in_hectares) AS INT) AS Area_in_hectares,
            TRY_CAST(TRIM(Production_in_tons) AS INT) AS Production_in_tons,
            TRY_CAST(TRIM(Yield_ton_per_hec) AS DECIMAL(12, 6)) AS Yield_ton_per_hec
        FROM bronze.Crop_production;

        SET @table_end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @table_start_time, @table_end_time) AS VARCHAR(20)) + ' seconds';
        PRINT '------------------------------------------------';

        -- 2. silver.crop_yield
        SET @table_start_time = GETDATE();
        PRINT '------------------------------------------------';
        PRINT 'Table: silver.crop_yield';
        PRINT '------------------------------------------------';
        PRINT '>> Truncating Table: silver.crop_yield';
        TRUNCATE TABLE silver.crop_yield;

        PRINT '>> Inserting Data Into: silver.crop_yield';
        INSERT INTO silver.crop_yield (
            State_Name,
            District_Name,
            Crop_Year,
            Season,
            Crop,
            Area,
            Production
        )
        SELECT 
            LOWER(NULLIF(TRIM(State_Name), '')) AS State_Name,
            LOWER(NULLIF(TRIM(District_Name), '')) AS District_Name,
            TRY_CAST(TRIM(Crop_Year) AS INT) AS Crop_Year,
            LOWER(NULLIF(TRIM(Season), '')) AS Season,
            LOWER(NULLIF(TRIM(Crop), '')) AS Crop,
            TRY_CAST(TRIM(Area) AS INT) AS Area,
            TRY_CAST(TRIM(Production) AS INT) AS Production
        FROM bronze.crop_yield;

        SET @table_end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @table_start_time, @table_end_time) AS VARCHAR(20)) + ' seconds';
        PRINT '------------------------------------------------';

        -- 3. silver.Data_after_rainfall
        SET @table_start_time = GETDATE();
        PRINT '------------------------------------------------';
        PRINT 'Table: silver.Data_after_rainfall';
        PRINT '------------------------------------------------';
        PRINT '>> Truncating Table: silver.Data_after_rainfall';
        TRUNCATE TABLE silver.Data_after_rainfall;

        PRINT '>> Inserting Data Into: silver.Data_after_rainfall';
        INSERT INTO silver.Data_after_rainfall (
            State_Name,
            Crop_Type,
            Crop,
            rainfall,
            Area_in_hectares,
            Production_in_tons,
            Yield_ton_per_hec
        )
        SELECT 
            LOWER(NULLIF(TRIM(State_Name), '')) AS State_Name,
            LOWER(NULLIF(TRIM(Crop_Type), '')) AS Crop_Type,
            LOWER(NULLIF(TRIM(Crop), '')) AS Crop,
            TRY_CAST(TRIM(rainfall) AS DECIMAL(12, 6)) AS rainfall,
            TRY_CAST(TRIM(Area_in_hectares) AS INT) AS Area_in_hectares,
            TRY_CAST(TRIM(Production_in_tons) AS INT) AS Production_in_tons,
            TRY_CAST(TRIM(Yield_ton_per_hec) AS DECIMAL(12, 6)) AS Yield_ton_per_hec
        FROM bronze.Data_after_rainfall;

        SET @table_end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @table_start_time, @table_end_time) AS VARCHAR(20)) + ' seconds';
        PRINT '------------------------------------------------';

        -- 4. silver.Fertilizer
        SET @table_start_time = GETDATE();
        PRINT '------------------------------------------------';
        PRINT 'Table: silver.Fertilizer';
        PRINT '------------------------------------------------';
        PRINT '>> Truncating Table: silver.Fertilizer';
        TRUNCATE TABLE silver.Fertilizer;

        PRINT '>> Inserting Data Into: silver.Fertilizer';
        INSERT INTO silver.Fertilizer (
            Crop,
            N,
            P,
            K,
            pH
        )
        SELECT 
            LOWER(NULLIF(TRIM(Crop), '')) AS Crop,
            TRY_CAST(TRIM(N) AS INT) AS N,
            TRY_CAST(TRIM(P) AS INT) AS P,
            TRY_CAST(TRIM(K) AS INT) AS K,
            TRY_CAST(TRIM(pH) AS DECIMAL(12, 6)) AS pH
        FROM bronze.Fertilizer;

        SET @table_end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @table_start_time, @table_end_time) AS VARCHAR(20)) + ' seconds';
        PRINT '------------------------------------------------';

        -- 5. silver.Final_Dataset_after_temperature
        SET @table_start_time = GETDATE();
        PRINT '------------------------------------------------';
        PRINT 'Table: silver.Final_Dataset_after_temperature';
        PRINT '------------------------------------------------';
        PRINT '>> Truncating Table: silver.Final_Dataset_after_temperature';
        TRUNCATE TABLE silver.Final_Dataset_after_temperature;

        PRINT '>> Inserting Data Into: silver.Final_Dataset_after_temperature';
        INSERT INTO silver.Final_Dataset_after_temperature (
            State_Name,
            Crop_Type,
            Crop,
            rainfall,
            temperature,
            Area_in_hectares,
            Production_in_tons,
            Yield_ton_per_hec
        )
        SELECT 
            LOWER(NULLIF(TRIM(State_Name), '')) AS State_Name,
            LOWER(NULLIF(TRIM(Crop_Type), '')) AS Crop_Type,
            LOWER(NULLIF(TRIM(Crop), '')) AS Crop,
            TRY_CAST(TRIM(rainfall) AS DECIMAL(12, 6)) AS rainfall,
            TRY_CAST(TRIM(temperature) AS DECIMAL(12, 6)) AS temperature,
            TRY_CAST(TRIM(Area_in_hectares) AS INT) AS Area_in_hectares,
            TRY_CAST(TRIM(Production_in_tons) AS INT) AS Production_in_tons,
            TRY_CAST(TRIM(Yield_ton_per_hec) AS DECIMAL(12, 6)) AS Yield_ton_per_hec
        FROM bronze.Final_Dataset_after_temperature;

        SET @table_end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @table_start_time, @table_end_time) AS VARCHAR(20)) + ' seconds';
        PRINT '------------------------------------------------';

        -- 6. silver.final_rainfall
        SET @table_start_time = GETDATE();
        PRINT '------------------------------------------------';
        PRINT 'Table: silver.final_rainfall';
        PRINT '------------------------------------------------';
        PRINT '>> Truncating Table: silver.final_rainfall';
        TRUNCATE TABLE silver.final_rainfall;

        PRINT '>> Inserting Data Into: silver.final_rainfall';
        INSERT INTO silver.final_rainfall (
            yearly_rainfall,
            kharif_rainfall,
            rabi_rainfall,
            summer_rainfall
        )
        SELECT 
            TRY_CAST(TRIM(yearly_rainfall) AS DECIMAL(12, 6)) AS yearly_rainfall,
            TRY_CAST(TRIM(kharif_rainfall) AS DECIMAL(12, 6)) AS kharif_rainfall,
            TRY_CAST(TRIM(rabi_rainfall) AS DECIMAL(12, 6)) AS rabi_rainfall,
            TRY_CAST(TRIM(summer_rainfall) AS DECIMAL(12, 6)) AS summer_rainfall
        FROM bronze.final_rainfall;

        SET @table_end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @table_start_time, @table_end_time) AS VARCHAR(20)) + ' seconds';
        PRINT '------------------------------------------------';

        -- 7. silver.final_temperature
        SET @table_start_time = GETDATE();
        PRINT '------------------------------------------------';
        PRINT 'Table: silver.final_temperature';
        PRINT '------------------------------------------------';
        PRINT '>> Truncating Table: silver.final_temperature';
        TRUNCATE TABLE silver.final_temperature;

        PRINT '>> Inserting Data Into: silver.final_temperature';
        INSERT INTO silver.final_temperature (
            States,
            kharif_temp,
            rabi_temp,
            summer_temp,
            yearly_temp
        )
        SELECT 
            LOWER(NULLIF(TRIM(States), '')) AS States,
            TRY_CAST(TRIM(kharif_temp) AS DECIMAL(12, 6)) AS kharif_temp,
            TRY_CAST(TRIM(rabi_temp) AS DECIMAL(12, 6)) AS rabi_temp,
            TRY_CAST(TRIM(summer_temp) AS DECIMAL(12, 6)) AS summer_temp,
            TRY_CAST(TRIM(yearly_temp) AS DECIMAL(12, 6)) AS yearly_temp
        FROM bronze.final_temperature;

        SET @table_end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @table_start_time, @table_end_time) AS VARCHAR(20)) + ' seconds';
        PRINT '------------------------------------------------';

        -- 8. silver.temperature
        SET @table_start_time = GETDATE();
        PRINT '------------------------------------------------';
        PRINT 'Table: silver.temperature';
        PRINT '------------------------------------------------';
        PRINT '>> Truncating Table: silver.temperature';
        TRUNCATE TABLE silver.temperature;

        PRINT '>> Inserting Data Into: silver.temperature';
        INSERT INTO silver.temperature (
            row_id,
            Jan,
            Feb,
            Mar,
            Apr,
            May,
            June,
            July,
            Aug,
            Sep,
            Oct,
            Nov,
            Dec
        )
        SELECT 
            LOWER(NULLIF(TRIM(row_id), '')) AS row_id,
            TRY_CAST(TRIM(Jan) AS DECIMAL(12, 6)) AS Jan,
            TRY_CAST(TRIM(Feb) AS DECIMAL(12, 6)) AS Feb,
            TRY_CAST(TRIM(Mar) AS DECIMAL(12, 6)) AS Mar,
            TRY_CAST(TRIM(Apr) AS DECIMAL(12, 6)) AS Apr,
            TRY_CAST(TRIM(May) AS DECIMAL(12, 6)) AS May,
            TRY_CAST(TRIM(June) AS DECIMAL(12, 6)) AS June,
            TRY_CAST(TRIM(July) AS DECIMAL(12, 6)) AS July,
            TRY_CAST(TRIM(Aug) AS DECIMAL(12, 6)) AS Aug,
            TRY_CAST(TRIM(Sep) AS DECIMAL(12, 6)) AS Sep,
            TRY_CAST(TRIM(Oct) AS DECIMAL(12, 6)) AS Oct,
            TRY_CAST(TRIM(Nov) AS DECIMAL(12, 6)) AS Nov,
            TRY_CAST(TRIM(Dec) AS DECIMAL(12, 6)) AS Dec
        FROM bronze.temperature;

        SET @table_end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @table_start_time, @table_end_time) AS VARCHAR(20)) + ' seconds';
        PRINT '------------------------------------------------';

        -- 9. silver.rainfall_validation
        SET @table_start_time = GETDATE();
        PRINT '------------------------------------------------';
        PRINT 'Table: silver.rainfall_validation';
        PRINT '------------------------------------------------';
        PRINT '>> Truncating Table: silver.rainfall_validation';
        TRUNCATE TABLE silver.rainfall_validation;

        PRINT '>> Inserting Data Into: silver.rainfall_validation';
        INSERT INTO silver.rainfall_validation (
            SUBDIVISION,
            YEAR,
            JAN,
            FEB,
            MAR,
            APR,
            MAY,
            JUN,
            JUL,
            AUG,
            SEP,
            OCT,
            NOV,
            DEC
        )
        SELECT 
            LOWER(NULLIF(TRIM(SUBDIVISION), '')) AS SUBDIVISION,
            TRY_CAST(TRIM(YEAR) AS INT) AS YEAR,
            TRY_CAST(TRIM(JAN) AS DECIMAL(12, 6)) AS JAN,
            TRY_CAST(TRIM(FEB) AS DECIMAL(12, 6)) AS FEB,
            TRY_CAST(TRIM(MAR) AS DECIMAL(12, 6)) AS MAR,
            TRY_CAST(TRIM(APR) AS DECIMAL(12, 6)) AS APR,
            TRY_CAST(TRIM(MAY) AS DECIMAL(12, 6)) AS MAY,
            TRY_CAST(TRIM(JUN) AS DECIMAL(12, 6)) AS JUN,
            TRY_CAST(TRIM(JUL) AS DECIMAL(12, 6)) AS JUL,
            TRY_CAST(TRIM(AUG) AS DECIMAL(12, 6)) AS AUG,
            TRY_CAST(TRIM(SEP) AS DECIMAL(12, 6)) AS SEP,
            TRY_CAST(TRIM(OCT) AS DECIMAL(12, 6)) AS OCT,
            TRY_CAST(TRIM(NOV) AS DECIMAL(12, 6)) AS NOV,
            TRY_CAST(TRIM(DEC) AS DECIMAL(12, 6)) AS DEC
        FROM bronze.rainfall_validation;

        SET @table_end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @table_start_time, @table_end_time) AS VARCHAR(20)) + ' seconds';
        PRINT '------------------------------------------------';

        SET @batch_end_time = GETDATE();
        PRINT '================================================';
        PRINT 'Loading Silver Layer is Completed';
        PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS VARCHAR(20)) + ' seconds';
        PRINT '================================================';
    END TRY
    BEGIN CATCH
        PRINT '================================================';
        PRINT 'ERROR OCCURRED DURING LOADING SILVER LAYER';
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number : ' + CAST(ERROR_NUMBER() AS VARCHAR(20));
        PRINT 'Error State  : ' + CAST(ERROR_STATE() AS VARCHAR(20));
        PRINT '================================================';
    END CATCH
END;
GO