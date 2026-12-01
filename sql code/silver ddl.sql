use crops 

GO

IF OBJECT_ID(N'silver.Crop_production', N'U') IS NOT NULL
     DROP TABLE silver.Crop_production

  GO

create table silver.Crop_production(State_Name varchar(255)
,Crop_Type varchar(255)
,Crop varchar(255)
,N INT
,P INT
,K INT
,pH DECIMAL(8,6)
,rainfall  DECIMAL(8,6)
,
temperature  DECIMAL(8,6) ,
Area_in_hectares INT,
Production_in_tons INT,
Yield_ton_per_hec  DECIMAL(8,6)

)

GO

IF OBJECT_ID(N'silver.crop_yield' , N'U') IS NOT NULL
   DROP TABLE silver.crop_yield 

GO

CREATE TABLE silver.crop_yield (
    State_Name VARCHAR(255),
    District_Name VARCHAR(255),
    Crop_Year INT,
    Season VARCHAR(255),
    Crop VARCHAR(255),
    Area INT,
    Production INT
);

GO

IF OBJECT_ID(N'Data_after_rainfall' , N'U') IS NOT NULL
   DROP TABLE  silver.Data_after_rainfall

GO
CREATE TABLE silver.Data_after_rainfall (
    State_Name VARCHAR(255),
    Crop_Type VARCHAR(255),
    Crop VARCHAR(255),
    rainfall  DECIMAL(8,8),
    Area_in_hectares INT,
    Production_in_tons INT,
    Yield_ton_per_hec DECIMAL(8,8)
);

GO
IF OBJECT_ID(N'silver.Fertilizer' , N'U') IS NOT NULL
   DROP TABLE silver.Fertilizer 

GO
CREATE TABLE silver.Fertilizer (
    Crop VARCHAR(255),
    N INT,
    P INT,
    K INT,
    pH DECIMAL(8,8)
);

GO
IF OBJECT_ID(N'silver.Final_Dataset_after_temperature' , N'U') IS NOT NULL
   DROP TABLE silver.Final_Dataset_after_temperature 

GO
CREATE TABLE silver.Final_Dataset_after_temperature (
    State_Name VARCHAR(255),
    Crop_Type VARCHAR(255),
    Crop VARCHAR(255),
    rainfall DECIMAL(8,8),
    temperature DECIMAL(8,8),
    Area_in_hectares INT,
    Production_in_tons INT,
    Yield_ton_per_hec DECIMAL(8,8)

    );

    GO
    IF OBJECT_ID(N'silver.final_rainfall ' , N'U') IS NOT NULL
   DROP TABLE silver.final_rainfall  

GO
    CREATE TABLE silver.final_rainfall (
    yearly_rainfall DECIMAL(8,8),
    kharif_rainfall DECIMAL(8,8),
    rabi_rainfall DECIMAL(8,8),
    summer_rainfall DECIMAL(8,8)
    );

    GO
    IF OBJECT_ID(N'silver.final_temperature' , N'U') IS NOT NULL
   DROP TABLE silver.final_temperature 

GO
    CREATE TABLE silver.final_temperature (
    States VARCHAR(255),
    kharif_temp DECIMAL(8,8),
    rabi_temp DECIMAL(8,8),
    summer_temp DECIMAL(8,8),
    yearly_temp DECIMAL(8,8)
);

 GO
 IF OBJECT_ID(N'silver.temperature ' , N'U') IS NOT NULL
   DROP TABLE silver.temperature  

GO
 CREATE TABLE silver.temperature (
    row_id VARCHAR(255),
    Jan DECIMAL(8,8),
    Feb DECIMAL(8,8),
    Mar DECIMAL(8,8),
    Apr DECIMAL(8,8),
    May DECIMAL(8,8),
    June DECIMAL(8,8),
    July DECIMAL(8,8),
    Aug DECIMAL(8,8),
    Sep DECIMAL(8,8),
    Oct DECIMAL(8,8),
    Nov DECIMAL(8,8),
    Dec DECIMAL(8,8)
);

GO
IF OBJECT_ID(N'silver.rainfall_validation' , N'U') IS NOT NULL
   DROP TABLE silver.rainfall_validation 

GO
CREATE TABLE silver.rainfall_validation (
    SUBDIVISION VARCHAR(255),
    YEAR INT,
    JAN DECIMAL(8,8),
    FEB DECIMAL(8,8),
    MAR DECIMAL(8,8),
    APR DECIMAL(8,8),
    MAY DECIMAL(8,8),
    JUN DECIMAL(8,8),
    JUL DECIMAL(8,8),
    AUG DECIMAL(8,8),
    SEP DECIMAL(8,8),
    OCT DECIMAL(8,8),
    NOV DECIMAL(8,8),
    DEC DECIMAL(8,8)
);

