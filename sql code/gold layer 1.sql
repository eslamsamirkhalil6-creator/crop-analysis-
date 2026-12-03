USE crops;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'gold')
    EXEC(N'CREATE SCHEMA gold;');
GO

-- 1. Dimension: Location (1 row per State_Name)
CREATE OR ALTER VIEW gold.dim_location
AS
WITH distinct_locations AS (
    SELECT DISTINCT
        State_Name
    FROM silver.Crop_production
    WHERE State_Name IS NOT NULL
)
SELECT
    ROW_NUMBER() OVER (ORDER BY State_Name) AS location_key,
    State_Name
FROM distinct_locations;
GO

-- 2. Dimension: Crop & Crop_Type (1 row per unique Crop + Crop_Type)
CREATE OR ALTER VIEW gold.dim_crop
AS
WITH distinct_crops AS (
    SELECT DISTINCT
        Crop,
        Crop_Type
    FROM silver.Crop_production
    WHERE Crop IS NOT NULL
       OR Crop_Type IS NOT NULL
)
SELECT
    ROW_NUMBER() OVER (ORDER BY Crop, Crop_Type) AS crop_key,
    Crop,
    Crop_Type
FROM distinct_crops;
GO

-- 3. Fact: Crop Production, Environment & Nutrients
CREATE OR ALTER VIEW gold.fact_crop_production
AS
SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            c.crop_key,
            l.location_key,
            s.row_idx
    ) AS fact_id,
    c.crop_key,
    l.location_key,
    s.row_idx,
    s.N,
    s.P,
    s.K,
    s.pH,
    s.rainfall,
    s.temperature,
    s.Area_in_hectares,
    s.Production_in_tons,
    s.Yield_ton_per_hec,
    CASE
        WHEN s.Area_in_hectares IS NOT NULL AND s.Area_in_hectares > 0 AND s.Production_in_tons IS NOT NULL
            THEN CAST(s.Production_in_tons / s.Area_in_hectares AS DECIMAL(12,6))
        ELSE NULL
    END AS calculated_yield_ton_per_hec
FROM silver.Crop_production AS s
LEFT JOIN gold.dim_crop AS c
    ON (s.Crop = c.Crop OR (s.Crop IS NULL AND c.Crop IS NULL))
   AND (s.Crop_Type = c.Crop_Type OR (s.Crop_Type IS NULL AND c.Crop_Type IS NULL))
LEFT JOIN gold.dim_location AS l
    ON (s.State_Name = l.State_Name OR (s.State_Name IS NULL AND l.State_Name IS NULL));
GO