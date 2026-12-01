USE crops;
GO

-- 1. silver.Crop_production
IF OBJECT_ID(N'silver.Crop_production', N'U') IS NOT NULL
    DROP TABLE silver.Crop_production;
GO
CREATE TABLE silver.Crop_production (
    row_idx INT,
    State_Name VARCHAR(255),
    Crop_Type VARCHAR(255),
    Crop VARCHAR(255),
    N INT,
    P INT,
    K INT,
    pH DECIMAL(12,6),
    rainfall DECIMAL(12,6),
    temperature DECIMAL(12,6),
    Area_in_hectares DECIMAL(12,6),
    Production_in_tons DECIMAL(12,6),
    Yield_ton_per_hec DECIMAL(12,6)
);
GO

-- 2. silver.crop_yield
IF OBJECT_ID(N'silver.crop_yield', N'U') IS NOT NULL
    DROP TABLE silver.crop_yield;
GO
CREATE TABLE silver.crop_yield (
    State_Name VARCHAR(255),
    District_Name VARCHAR(255),
    Crop_Year INT,
    Season VARCHAR(255),
    Crop VARCHAR(255),
    Area DECIMAL(12,6),
    Production DECIMAL(12,6)
);
GO

-- 3. silver.Data_after_rainfall
IF OBJECT_ID(N'silver.Data_after_rainfall', N'U') IS NOT NULL
    DROP TABLE silver.Data_after_rainfall;
GO
CREATE TABLE silver.Data_after_rainfall (
    State_Name VARCHAR(255),
    Crop_Type VARCHAR(255),
    Crop VARCHAR(255),
    rainfall DECIMAL(12,6),
    Area_in_hectares DECIMAL(12,6),
    Production_in_tons DECIMAL(12,6),
    Yield_ton_per_hec DECIMAL(12,6)
);
GO

-- 4. silver.Fertilizer
IF OBJECT_ID(N'silver.Fertilizer', N'U') IS NOT NULL
    DROP TABLE silver.Fertilizer;
GO
CREATE TABLE silver.Fertilizer (
    Crop VARCHAR(255),
    N INT,
    P INT,
    K INT,
    pH DECIMAL(12,6)
);
GO

-- 5. silver.Final_Dataset_after_temperature
IF OBJECT_ID(N'silver.Final_Dataset_after_temperature', N'U') IS NOT NULL
    DROP TABLE silver.Final_Dataset_after_temperature;
GO
CREATE TABLE silver.Final_Dataset_after_temperature (
    State_Name VARCHAR(255),
    Crop_Type VARCHAR(255),
    Crop VARCHAR(255),
    rainfall DECIMAL(12,6),
    temperature DECIMAL(12,6),
    Area_in_hectares DECIMAL(12,6),
    Production_in_tons DECIMAL(12,6),
    Yield_ton_per_hec DECIMAL(12,6)
);
GO

-- 6. silver.final_rainfall
IF OBJECT_ID(N'silver.final_rainfall', N'U') IS NOT NULL
    DROP TABLE silver.final_rainfall;
GO
CREATE TABLE silver.final_rainfall (
    yearly_rainfall DECIMAL(12,6),
    kharif_rainfall DECIMAL(12,6),
    rabi_rainfall DECIMAL(12,6),
    summer_rainfall DECIMAL(12,6)
);
GO

-- 7. silver.final_temperature
IF OBJECT_ID(N'silver.final_temperature', N'U') IS NOT NULL
    DROP TABLE silver.final_temperature;
GO
CREATE TABLE silver.final_temperature (
    States VARCHAR(255),
    kharif_temp DECIMAL(12,6),
    rabi_temp DECIMAL(12,6),
    summer_temp DECIMAL(12,6),
    yearly_temp DECIMAL(12,6)
);
GO

-- 8. silver.temperature
IF OBJECT_ID(N'silver.temperature', N'U') IS NOT NULL
    DROP TABLE silver.temperature;
GO
CREATE TABLE silver.temperature (
    row_id VARCHAR(255),
    Jan DECIMAL(12,6),
    Feb DECIMAL(12,6),
    Mar DECIMAL(12,6),
    Apr DECIMAL(12,6),
    May DECIMAL(12,6),
    June DECIMAL(12,6),
    July DECIMAL(12,6),
    Aug DECIMAL(12,6),
    Sep DECIMAL(12,6),
    Oct DECIMAL(12,6),
    Nov DECIMAL(12,6),
    Dec DECIMAL(12,6)
);
GO

-- 9. silver.rainfall_validation
IF OBJECT_ID(N'silver.rainfall_validation', N'U') IS NOT NULL
    DROP TABLE silver.rainfall_validation;
GO
CREATE TABLE silver.rainfall_validation (
    SUBDIVISION VARCHAR(255),
    YEAR INT,
    JAN DECIMAL(12,6),
    FEB DECIMAL(12,6),
    MAR DECIMAL(12,6),
    APR DECIMAL(12,6),
    MAY DECIMAL(12,6),
    JUN DECIMAL(12,6),
    JUL DECIMAL(12,6),
    AUG DECIMAL(12,6),
    SEP DECIMAL(12,6),
    OCT DECIMAL(12,6),
    NOV DECIMAL(12,6),
    DEC DECIMAL(12,6)
);
GO