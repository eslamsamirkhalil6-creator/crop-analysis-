
SELECT
    (SELECT COUNT(*) FROM silver.Crop_production) AS silver_rows,
    (SELECT COUNT(*) FROM gold.fact_crop_production) AS fact_rows;


SELECT COUNT(*) AS total_crop_rows, COUNT(DISTINCT crop_key) AS unique_crop_keys
FROM gold.dim_crop;

SELECT COUNT(*) AS total_loc_rows, COUNT(DISTINCT location_key) AS unique_loc_keys
FROM gold.dim_location;


USE crops;
GO


SELECT
    COUNT(*) AS total_fact_rows,
    SUM(CASE WHEN crop_key IS NULL THEN 1 ELSE 0 END) AS null_crop_keys,
    SUM(CASE WHEN location_key IS NULL THEN 1 ELSE 0 END) AS null_location_keys,
    SUM(CASE WHEN Area_in_hectares IS NULL OR Area_in_hectares <= 0 THEN 1 ELSE 0 END) AS invalid_or_null_area,
    SUM(CASE WHEN Production_in_tons IS NULL OR Production_in_tons < 0 THEN 1 ELSE 0 END) AS invalid_or_null_production,
    SUM(CASE WHEN rainfall IS NULL THEN 1 ELSE 0 END) AS null_rainfall,
    SUM(CASE WHEN temperature IS NULL THEN 1 ELSE 0 END) AS null_temperature,
    SUM(CASE WHEN N IS NULL OR P IS NULL OR K IS NULL THEN 1 ELSE 0 END) AS null_npk
FROM gold.fact_crop_production;




USE crops;
GO

-- الحدود الدنيا والعليا والمتوسطات في الـ Fact
SELECT
    MIN(rainfall) AS min_rainfall,
    MAX(rainfall) AS max_rainfall,
    MIN(temperature) AS min_temp,
    MAX(temperature) AS max_temp,
    MIN(pH) AS min_ph,
    MAX(pH) AS max_ph,
    MIN(Area_in_hectares) AS min_area,
    MAX(Area_in_hectares) AS max_area,
    MIN(Production_in_tons) AS min_prod,
    MAX(Production_in_tons) AS max_prod,
    MIN(Yield_ton_per_hec) AS min_yield,
    MAX(Yield_ton_per_hec) AS max_yield
FROM gold.fact_crop_production;

-- فحص المئينات (25%, 50%, 75%, 99%) لاكتشاف الـ Outliers في Yield و Area و Production
SELECT DISTINCT
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY Yield_ton_per_hec) OVER () AS yield_p25,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY Yield_ton_per_hec) OVER () AS yield_median,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY Yield_ton_per_hec) OVER () AS yield_p75,
    PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY Yield_ton_per_hec) OVER () AS yield_p99,
    PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY Area_in_hectares) OVER () AS area_p99
FROM gold.fact_crop_production
WHERE Yield_ton_per_hec IS NOT NULL
  AND Area_in_hectares IS NOT NULL;

-- أعلى 20 سجل من حيث الإنتاجية (لمراجعة هل هي حقيقية أم ناتجة عن مساحة صغيرة جداً)
SELECT TOP (20)
    f.fact_id,
    l.State_Name,
    c.Crop,
    c.Crop_Type,
    f.Area_in_hectares,
    f.Production_in_tons,
    f.Yield_ton_per_hec,
    f.calculated_yield_ton_per_hec,
    f.rainfall,
    f.temperature
FROM gold.fact_crop_production AS f
LEFT JOIN gold.dim_location AS l ON f.location_key = l.location_key
LEFT JOIN gold.dim_crop AS c ON f.crop_key = c.crop_key
ORDER BY f.Yield_ton_per_hec DESC;

SELECT
    COUNT(*) AS orphan_crop_rows
FROM gold.fact_crop_production AS f
LEFT JOIN gold.dim_crop AS c
    ON f.crop_key = c.crop_key
WHERE c.crop_key IS NULL;

SELECT
    COUNT(*) AS orphan_location_rows
FROM gold.fact_crop_production AS f
LEFT JOIN gold.dim_location AS l
    ON f.location_key = l.location_key
WHERE l.location_key IS NULL;



USE crops;
GO

-- 1. فحص الفروق الكبيرة بين Yield المسجل والمحسوب (أكبر من 5%)
SELECT
    COUNT(*) AS mismatched_yield_rows
FROM gold.fact_crop_production
WHERE Yield_ton_per_hec IS NOT NULL
  AND calculated_yield_ton_per_hec IS NOT NULL
  AND calculated_yield_ton_per_hec > 0
  AND ABS(Yield_ton_per_hec - calculated_yield_ton_per_hec) / calculated_yield_ton_per_hec > 0.05;

-- 2. فحص وجود NULLs في الـ Views التلاتة
SELECT
    'vw_rainfall_impact' AS view_name,
    COUNT(*) AS null_rows
FROM gold.vw_rainfall_impact
WHERE State_Name IS NULL
   OR Crop IS NULL
   OR avg_yield_ton_per_hec IS NULL

UNION ALL

SELECT
    'vw_temperature_impact' AS view_name,
    COUNT(*) AS null_rows
FROM gold.vw_temperature_impact
WHERE State_Name IS NULL
   OR Crop IS NULL
   OR avg_yield_ton_per_hec IS NULL

UNION ALL

SELECT
    'vw_npk_yield_analysis' AS view_name,
    COUNT(*) AS null_rows
FROM gold.vw_npk_yield_analysis
WHERE Crop IS NULL
   OR avg_yield_ton_per_hec IS NULL;