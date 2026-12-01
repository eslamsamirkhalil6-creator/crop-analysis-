
USE crops;
GO

-- 1. bronze.Crop_production (includes leading index column from CSV)
IF OBJECT_ID(N'bronze.Crop_production', N'U') IS NOT NULL
    DROP TABLE bronze.Crop_production;
GO
CREATE TABLE bronze.Crop_production (
    row_idx VARCHAR(255),
    State_Name VARCHAR(255),
    Crop_Type VARCHAR(255),
    Crop VARCHAR(255),
    N VARCHAR(255),
    P VARCHAR(255),
    K VARCHAR(255),
    pH VARCHAR(255),
    rainfall VARCHAR(255),
    temperature VARCHAR(255),
    Area_in_hectares VARCHAR(255),
    Production_in_tons VARCHAR(255),
    Yield_ton_per_hec VARCHAR(255)
);
GO

-- 2. bronze.crop_yield
IF OBJECT_ID(N'bronze.crop_yield', N'U') IS NOT NULL
    DROP TABLE bronze.crop_yield;
GO
CREATE TABLE bronze.crop_yield (
    State_Name VARCHAR(255),
    District_Name VARCHAR(255),
    Crop_Year VARCHAR(255),
    Season VARCHAR(255),
    Crop VARCHAR(255),
    Area VARCHAR(255),
    Production VARCHAR(255)
);
GO

-- 3. bronze.Data_after_rainfall
IF OBJECT_ID(N'bronze.Data_after_rainfall', N'U') IS NOT NULL
    DROP TABLE bronze.Data_after_rainfall;
GO
CREATE TABLE bronze.Data_after_rainfall (
    State_Name VARCHAR(255),
    Crop_Type VARCHAR(255),
    Crop VARCHAR(255),
    rainfall VARCHAR(255),
    Area_in_hectares VARCHAR(255),
    Production_in_tons VARCHAR(255),
    Yield_ton_per_hec VARCHAR(255)
);
GO

-- 4. bronze.Fertilizer
IF OBJECT_ID(N'bronze.Fertilizer', N'U') IS NOT NULL
    DROP TABLE bronze.Fertilizer;
GO
CREATE TABLE bronze.Fertilizer (
    Crop VARCHAR(255),
    N VARCHAR(255),
    P VARCHAR(255),
    K VARCHAR(255),
    pH VARCHAR(255)
);
GO

-- 5. bronze.Final_Dataset_after_temperature
IF OBJECT_ID(N'bronze.Final_Dataset_after_temperature', N'U') IS NOT NULL
    DROP TABLE bronze.Final_Dataset_after_temperature;
GO
CREATE TABLE bronze.Final_Dataset_after_temperature (
    State_Name VARCHAR(255),
    Crop_Type VARCHAR(255),
    Crop VARCHAR(255),
    rainfall VARCHAR(255),
    temperature VARCHAR(255),
    Area_in_hectares VARCHAR(255),
    Production_in_tons VARCHAR(255),
    Yield_ton_per_hec VARCHAR(255)
);
GO

-- 6. bronze.final_rainfall
IF OBJECT_ID(N'bronze.final_rainfall', N'U') IS NOT NULL
    DROP TABLE bronze.final_rainfall;
GO
CREATE TABLE bronze.final_rainfall (
    yearly_rainfall VARCHAR(255),
    kharif_rainfall VARCHAR(255),
    rabi_rainfall VARCHAR(255),
    summer_rainfall VARCHAR(255)
);
GO

-- 7. bronze.final_temperature
IF OBJECT_ID(N'bronze.final_temperature', N'U') IS NOT NULL
    DROP TABLE bronze.final_temperature;
GO
CREATE TABLE bronze.final_temperature (
    States VARCHAR(255),
    kharif_temp VARCHAR(255),
    rabi_temp VARCHAR(255),
    summer_temp VARCHAR(255),
    yearly_temp VARCHAR(255)
);
GO

-- 8. bronze.temperature
IF OBJECT_ID(N'bronze.temperature', N'U') IS NOT NULL
    DROP TABLE bronze.temperature;
GO
CREATE TABLE bronze.temperature (
    row_id VARCHAR(255),
    Jan VARCHAR(255),
    Feb VARCHAR(255),
    Mar VARCHAR(255),
    Apr VARCHAR(255),
    May VARCHAR(255),
    June VARCHAR(255),
    July VARCHAR(255),
    Aug VARCHAR(255),
    Sep VARCHAR(255),
    Oct VARCHAR(255),
    Nov VARCHAR(255),
    Dec VARCHAR(255)
);
GO

-- 9. bronze.rainfall_validation
IF OBJECT_ID(N'bronze.rainfall_validation', N'U') IS NOT NULL
    DROP TABLE bronze.rainfall_validation;
GO
CREATE TABLE bronze.rainfall_validation (
    SUBDIVISION VARCHAR(255),
    YEAR VARCHAR(255),
    JAN VARCHAR(255),
    FEB VARCHAR(255),
    MAR VARCHAR(255),
    APR VARCHAR(255),
    MAY VARCHAR(255),
    JUN VARCHAR(255),
    JUL VARCHAR(255),
    AUG VARCHAR(255),
    SEP VARCHAR(255),
    OCT VARCHAR(255),
    NOV VARCHAR(255),
    DEC VARCHAR(255)
);
GO