USE crops;
GO


CREATE OR ALTER VIEW gold.vw_rainfall_impact
AS
WITH rainfall_bucketed AS (
    SELECT
        f.location_key,
        f.crop_key,
        f.rainfall,
        f.Area_in_hectares,
        f.Production_in_tons,
        COALESCE(f.Yield_ton_per_hec, f.calculated_yield_ton_per_hec) AS effective_yield,
        CASE
            WHEN f.rainfall IS NULL THEN 'unknown'
            WHEN f.rainfall < 200 THEN '1. low (< 200)'
            WHEN f.rainfall < 600 THEN '2. moderate (200 - < 600)'
            WHEN f.rainfall < 1200 THEN '3. high (600 - < 1200)'
            ELSE '4. very high (>= 1200)'
        END AS rainfall_band
    FROM gold.fact_crop_production AS f
)
SELECT
    l.State_Name,
    c.Crop,
    c.Crop_Type,
    rb.rainfall_band,
    COUNT(*) AS record_count,
    CAST(AVG(rb.rainfall) AS DECIMAL(12,6)) AS avg_rainfall,
    CAST(SUM(rb.Area_in_hectares) AS DECIMAL(18,6)) AS total_area_ha,
    CAST(SUM(rb.Production_in_tons) AS DECIMAL(18,6)) AS total_production_tons,
    CAST(AVG(rb.effective_yield) AS DECIMAL(12,6)) AS avg_yield_ton_per_hec,
    CAST(
        CASE
            WHEN SUM(rb.Area_in_hectares) > 0
                THEN SUM(rb.Production_in_tons) / SUM(rb.Area_in_hectares)
            ELSE NULL
        END AS DECIMAL(12,6)
    ) AS weighted_yield_ton_per_hec
FROM rainfall_bucketed AS rb
LEFT JOIN gold.dim_location AS l
    ON rb.location_key = l.location_key
LEFT JOIN gold.dim_crop AS c
    ON rb.crop_key = c.crop_key
GROUP BY
    l.State_Name,
    c.Crop,
    c.Crop_Type,
    rb.rainfall_band;
GO


CREATE OR ALTER VIEW gold.vw_temperature_impact
AS
WITH temp_bucketed AS (
    SELECT
        f.location_key,
        f.crop_key,
        f.temperature,
        f.Area_in_hectares,
        f.Production_in_tons,
        COALESCE(f.Yield_ton_per_hec, f.calculated_yield_ton_per_hec) AS effective_yield,
        CASE
            WHEN f.temperature IS NULL THEN 'unknown'
            WHEN f.temperature < 20 THEN '1. cool (< 20 C)'
            WHEN f.temperature < 27 THEN '2. warm (20 - < 27 C)'
            WHEN f.temperature < 32 THEN '3. hot (27 - < 32 C)'
            ELSE '4. very hot (>= 32 C)'
        END AS temperature_band
    FROM gold.fact_crop_production AS f
)
SELECT
    l.State_Name,
    c.Crop,
    c.Crop_Type,
    tb.temperature_band,
    COUNT(*) AS record_count,
    CAST(AVG(tb.temperature) AS DECIMAL(12,6)) AS avg_temperature,
    CAST(MIN(tb.temperature) AS DECIMAL(12,6)) AS min_temperature,
    CAST(MAX(tb.temperature) AS DECIMAL(12,6)) AS max_temperature,
    CAST(SUM(tb.Area_in_hectares) AS DECIMAL(18,6)) AS total_area_ha,
    CAST(SUM(tb.Production_in_tons) AS DECIMAL(18,6)) AS total_production_tons,
    CAST(AVG(tb.effective_yield) AS DECIMAL(12,6)) AS avg_yield_ton_per_hec,
    CAST(
        CASE
            WHEN SUM(tb.Area_in_hectares) > 0
                THEN SUM(tb.Production_in_tons) / SUM(tb.Area_in_hectares)
            ELSE NULL
        END AS DECIMAL(12,6)
    ) AS weighted_yield_ton_per_hec
FROM temp_bucketed AS tb
LEFT JOIN gold.dim_location AS l
    ON tb.location_key = l.location_key
LEFT JOIN gold.dim_crop AS c
    ON tb.crop_key = c.crop_key
GROUP BY
    l.State_Name,
    c.Crop,
    c.Crop_Type,
    tb.temperature_band;
GO

CREATE OR ALTER VIEW gold.vw_npk_yield_analysis
AS
WITH npk_bucketed AS (
    SELECT
        f.location_key,
        f.crop_key,
        f.N,
        f.P,
        f.K,
        f.pH,
        f.Area_in_hectares,
        f.Production_in_tons,
        COALESCE(f.Yield_ton_per_hec, f.calculated_yield_ton_per_hec) AS effective_yield,
        CASE
            WHEN f.N IS NULL THEN 'unknown'
            WHEN f.N < 50 THEN '1. low N (< 50)'
            WHEN f.N <= 100 THEN '2. medium N (50 - 100)'
            ELSE '3. high N (> 100)'
        END AS n_band,
        CASE
            WHEN f.K IS NULL THEN 'unknown'
            WHEN f.K < 30 THEN '1. low K (< 30)'
            WHEN f.K <= 70 THEN '2. medium K (30 - 70)'
            ELSE '3. high K (> 70)'
        END AS k_band
    FROM gold.fact_crop_production AS f
)
SELECT
    c.Crop,
    c.Crop_Type,
    nb.n_band,
    nb.k_band,
    COUNT(*) AS record_count,
    CAST(AVG(CAST(nb.N AS DECIMAL(12,4))) AS DECIMAL(12,6)) AS avg_N,
    CAST(AVG(CAST(nb.P AS DECIMAL(12,4))) AS DECIMAL(12,6)) AS avg_P,
    CAST(AVG(CAST(nb.K AS DECIMAL(12,4))) AS DECIMAL(12,6)) AS avg_K,
    CAST(AVG(nb.pH) AS DECIMAL(12,6)) AS avg_pH,
    CAST(SUM(nb.Area_in_hectares) AS DECIMAL(18,6)) AS total_area_ha,
    CAST(SUM(nb.Production_in_tons) AS DECIMAL(18,6)) AS total_production_tons,
    CAST(AVG(nb.effective_yield) AS DECIMAL(12,6)) AS avg_yield_ton_per_hec,
    CAST(
        CASE
            WHEN SUM(nb.Area_in_hectares) > 0
                THEN SUM(nb.Production_in_tons) / SUM(nb.Area_in_hectares)
            ELSE NULL
        END AS DECIMAL(12,6)
    ) AS weighted_yield_ton_per_hec
FROM npk_bucketed AS nb
LEFT JOIN gold.dim_crop AS c
    ON nb.crop_key = c.crop_key
GROUP BY
    c.Crop,
    c.Crop_Type,
    nb.n_band,
    nb.k_band;
GO