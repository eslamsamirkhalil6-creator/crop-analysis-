# Indian Agriculture & Crop Yield Data Warehouse

An end-to-end Data Warehousing and Analytics pipeline built on **Microsoft SQL Server** using the **Medallion Architecture** (`Bronze` $\rightarrow$ `Silver` $\rightarrow$ `Gold`). The project ingests multi-source agricultural, soil nutrient (`N-P-K`, `pH`), and historical climate (`rainfall`, `temperature`) datasets, cleans and standardizes them into relational schemas, and prepares them for analytical modeling.

---

## 🏗️ Data Architecture (Medallion Approach)

The warehouse is structured into three progressive layers to ensure data lineage, fault tolerance, and clean separation of concerns:

```text
+-------------------+       +------------------------+       +-----------------------+
|   Raw CSV Files   | ----> |     Bronze Layer       | ----> |     Silver Layer      |
| (Kaggle Datasets) |       |  (Raw Ingestion / ELT) |       | (Cleaned & Typed ETL) |
+-------------------+       +------------------------+       +-----------------------+
                                                                         |
                                                                         v
                                                             +-----------------------+
                                                             |      Gold Layer       |
                                                             | (Business Views / BI) |
                                                             +-----------------------+
```

---

### 1. Bronze Layer (Raw Ingestion & Staging)
* **Design Philosophy:** Schema-on-read / fault-tolerant raw data landing zone.
* **Ingested Tables (9 Source Datasets):**
  * `bronze.Crop_production`
  * `bronze.crop_yield`
  * `bronze.Data_after_rainfall`
  * `bronze.Fertilizer`
  * `bronze.Final_Dataset_after_temperature`
  * `bronze.final_rainfall`
  * `bronze.final_temperature`
  * `bronze.temperature`
  * `bronze.rainfall_validation`
* **Why `VARCHAR(255)` for Every Column?**
  * Raw CSV files frequently contain inconsistent formatting, leading/trailing whitespaces, empty strings (`''`), or non-numeric placeholders (`'NA'`, `'null'`).
  * Defining all columns as `VARCHAR(255)` prevents `BULK INSERT` type-conversion failures, guarantees 100% raw data preservation, and decouples ingestion stability from downstream cleansing logic.

---

### 2. Silver Layer (Data Cleansing, Standardization & Typing)
* **Design Philosophy:** Transform raw string staging tables into clean, strongly-typed, analytics-ready relational tables via a single idempotent Stored Procedure (`silver.load_silver`).
* **Data Cleansing & Transformation Pipeline:**
  * **Whitespace Removal (`TRIM`):** Applied `TRIM()` across all text and numeric fields prior to casting to strip hidden leading and trailing spaces that would otherwise break `JOIN`s, `GROUP BY` aggregations, or type conversions.
  * **Empty String to `NULL` Normalization (`NULLIF`):** Wrapped cleaned text fields in `NULLIF(TRIM(col), '')` so blank strings from CSV files are properly stored as true SQL `NULL` values rather than empty text.
  * **Case Standardization (`LOWER`):** Standardized all categorical attributes (`State_Name`, `District_Name`, `Crop_Type`, `Crop`, `Season`, `SUBDIVISION`, `States`, `row_id`) using `LOWER(NULLIF(TRIM(col), ''))` to eliminate case-sensitivity mismatches and duplicate groupings while keeping the SQL transformation logic clean and maintainable.
  * **Fault-Tolerant Type Casting (`TRY_CAST`):**
    * Cast integer metrics (`N`, `P`, `K`, `Area`, `Area_in_hectares`, `Production`, `Production_in_tons`, `Crop_Year`, `YEAR`) using `TRY_CAST(TRIM(col) AS INT)`.
    * Cast continuous environmental and yield metrics (`pH`, `rainfall`, `temperature`, `Yield_ton_per_hec`, monthly climate averages) using `TRY_CAST(TRIM(col) AS DECIMAL(12, 6))`—avoiding `DECIMAL(8,8)` arithmetic overflow issues on values $\ge 1.0$.
    * Using `TRY_CAST` ensures malformed records gracefully resolve to `NULL` instead of crashing the entire ETL batch.
  * **Historical Year Preservation:** Kept temporal columns (`Crop_Year`, `YEAR`) as clean `INT` attributes rather than decomposing them into full calendar dates, matching the annual granularity of the source datasets.
* **Idempotency, Observability & Error Handling (`silver.load_silver`):**
  * **Full Refresh Pattern (`TRUNCATE` + `INSERT`):** Each table is truncated immediately before loading so `EXEC silver.load_silver` can be re-run safely without duplicating rows.
  * **Granular Execution Logging:** Tracks both individual table load durations (`@table_start_time` / `@table_end_time`) and overall batch execution time (`@batch_start_time` / `@batch_end_time`) via `DATEDIFF`.
  * **Structured Exception Handling (`TRY...CATCH`):** Captures and prints `ERROR_MESSAGE()`, `ERROR_NUMBER()`, and `ERROR_STATE()` for rapid debugging if any table load fails.

---

### 3. Gold Layer (Analytics & Business Logic — *In Progress*)
* **Design Philosophy:** Consumption-ready analytical views (`Views`) tailored for BI reporting (Power BI) and ad-hoc agricultural/climate analysis.
* **Why Views over Physical Tables?** Given the current dataset scale, exposing the Gold layer as SQL `Views` avoids redundant storage consumption and guarantees real-time data freshness whenever `silver.load_silver` refreshes the underlying Silver tables.

---

## 📈 Scalability & Performance Engineering Decisions

A core principle of this architecture is **right-sizing engineering complexity to actual data volume** rather than over-engineering:

| Optimization Technique | Current Project Decision | When to Implement in Production |
| :--- | :--- | :--- |
| **Table Partitioning** *(e.g., Partitioning by `Crop_Year`)* | **Not Implemented.** Current row counts fit comfortably in memory and execute sub-second scans without partition pruning overhead. | When historical data scales to tens of millions of rows across multi-year spans, or when implementing sliding-window archival/retention policies. |
| **Clustered Columnstore Indexes (CCI)** | **Not Implemented.** Standard heap/rowstore structures provide optimal simplicity and fast load times at the current dataset size. | When Fact tables grow into multi-million-row analytical workloads requiring high compression ratios and **Segment Elimination** (Min/Max rowgroup metadata filtering) for heavy aggregations. |
| **B-Tree Indexes on Dimensions** | **Minimal / Deferred.** Joins across small lookup dimensions do not suffer from key-lookup bottlenecks at current scale. | When Dimension tables grow significantly or serve high-concurrency OLAP/BI dashboards with frequent point lookups. |

---

## 🚀 Project Roadmap
- [x] **Bronze Layer:** Database setup, schemas, and fault-tolerant `VARCHAR(255)` DDL + `BULK INSERT` ingestion scripts.
- [x] **Silver Layer:** Typed DDL (`DECIMAL(12,6)` / `INT`), `TRIM` / `NULLIF` / `LOWER` / `TRY_CAST` cleansing rules, and `silver.load_silver` stored procedure with execution timing and `TRY...CATCH` logging.
- [x] **Gold Layer:** Analytical Star Schema / Business Views joining crop production, soil nutrients, and climate metrics.
- [x] **Data Quality & Validation:** Automated reconciliation checks between Bronze and Silver row counts and null distributions.


# Indian Crop Production, Climate & Soil Nutrients Analytics Pipeline

End-to-end SQL Server data warehousing and analytics engineering project built around the **Medallion Architecture (`bronze`, `silver`, `gold`)** using the Kaggle Indian agricultural crop production dataset (`Crop_production.csv`, **99,849** records across **33** states and **53** crops)[cite: 1].

---

## Key Analytical Questions

1. **Rainfall Impact on Agriculture & Yield:** How do cultivated area (`Area_in_hectares`), total production (`Production_in_tons`), and yield per hectare (`Yield_ton_per_hec`) vary across rainfall levels, crops, and states?
2. **Temperature Impact on Crops & Yield:** How do temperature ranges affect yield and production across crops and regions, and where do extreme values or outliers appear?
3. **Nitrogen (`N`) and Potassium (`K`) Impact on Crop Output:** How do varying levels of Nitrogen (`N`) and Potassium (`K`) relate to production volume and yield per hectare, and how does crop-level behavior compare with aggregate patterns?

---

## Architecture & Implementation Progress

### 1. Bronze Layer (`bronze`)
- Stores raw ingested data from `Crop_production.csv` along with technical tracking columns such as `row_idx` to preserve original row ordering and resolve index-column ambiguity during ingestion.
- Uses explicit schemas and stored procedures for repeatable loading into SQL Server.

### 2. Silver Layer (`silver`)
- Cleans and standardizes raw records into typed columns (including `DECIMAL(12,6)` precision for continuous metrics) with safe conversions (`TRY_CAST`), execution logging, and exclusion of raw index noise.
- Covers the `crops` domain tables and prepares clean analytical attributes (`State_Name`, `Crop`, `Crop_Type`, `N`, `P`, `K`, `pH`, `rainfall`, `temperature`, `Area_in_hectares`, `Production_in_tons`, `Yield_ton_per_hec`).

### 3. Gold Layer (`gold` — Star Schema & Analytical Views)
Designed as a **Logical Star Schema** enforcing clean **One-to-Many (`1:*`)** relationships from dimensions to the fact layer to avoid fan-outs, duplicate keys, or many-to-many traps:

- **`gold.dim_location` (Dimension — `1`):** Unique state dimension (`33` unique `State_Name` values)[cite: 1] with surrogate key `location_key` generated via `ROW_NUMBER()`.
- **`gold.dim_crop` (Dimension — `1`):** Unique crop-and-type dimension (`121` unique `(Crop, Crop_Type)` combinations across `kharif`, `rabi`, `whole year`, and `summer`)[cite: 1] with surrogate key `crop_key` generated via `ROW_NUMBER()`.
- **`gold.fact_crop_production` (Fact — `*`):** Grain at the individual crop production & environmental observation level (**99,849** rows matching `silver.Crop_production`)[cite: 1], linking `crop_key` and `location_key` alongside soil nutrients (`N`, `P`, `K`, `pH`), climate variables (`rainfall`, `temperature`), area, production, recorded `Yield_ton_per_hec`, and `calculated_yield_ton_per_hec` (`Production_in_tons / Area_in_hectares` when area `> 0`).

#### Gold Analytical Views
Implemented as SQL Views to avoid duplicate physical storage while keeping outputs always synchronized with upstream loads:
- **`gold.vw_rainfall_impact`:** Buckets rainfall (`< 200`, `200 - < 600`, `600 - < 1200`, `>= 1200`) and aggregates record counts, average rainfall, total area, total production, simple average yield (`avg_yield_ton_per_hec`), and area-weighted yield (`weighted_yield_ton_per_hec` = `SUM(Production) / SUM(Area)`).
- **`gold.vw_temperature_impact`:** Buckets temperature (`< 20 C`, `20 - < 27 C`, `27 - < 32 C`, `>= 32 C`) with min/avg/max temperature, total area, total production, average yield, and area-weighted yield by state, crop, and crop type.
- **`gold.vw_npk_yield_analysis`:** Buckets Nitrogen (`N`: `< 50`, `50 - 100`, `> 100`) and Potassium (`K`: `< 30`, `30 - 70`, `> 70`) alongside `P`, `pH`, area, production, average yield, and area-weighted yield.

---

## Gold Layer Data Quality & Validation Findings

Validation queries executed on SQL Server (`crops` database) confirmed structural integrity and surfaced key data characteristics before visualization[cite: 1, 2, 3]:

- **Row Count & Key Uniqueness:** `99,849` rows in both `silver.Crop_production` and `gold.fact_crop_production`; `121/121` unique keys in `gold.dim_crop`; `33/33` unique keys in `gold.dim_location`[cite: 1].
- **Referential Integrity & View Nulls:** `0` null foreign keys (`crop_key`, `location_key`), `0` orphan dimension joins, `0` major mismatches (`> 5%`) between recorded and calculated yield, and `0` null rows in core analytical fields across all three Gold views[cite: 1, 2, 3].
- **Partial Nulls & Outliers:**
  - `254` records have null or non-positive production values (`invalid_or_null_production = 254`), while `Area_in_hectares`, `rainfall`, `temperature`, and `N/P/K` have `0` nulls in the fact checks[cite: 1].
  - Yield exhibits strong right-skewness (`p25 ≈ 0.59`, `median ≈ 1.33`, `p75 ≈ 3.00`, `p99 ≈ 36.48`, with extreme spikes such as `9,801` on very small land areas like `1.0` hectare)[cite: 1, 2], making **area-weighted yield** and sample-size context essential during analysis.
  - Certain crops (such as `rice`) show fixed/reference NPK values across records in this dataset, meaning aggregate NPK differences partially reflect differences across crop types rather than controlled fertilizer trials on a single crop.

---

## Next Steps

1. Connect the Gold Star Schema (`dim_location`, `dim_crop`, `fact_crop_production`) and analytical views to **Power BI** using `1:*` single-direction relationships and DAX measures.
2. Build interactive report pages covering rainfall, temperature, and NPK (`N` & `K`) impact with outlier-aware context.