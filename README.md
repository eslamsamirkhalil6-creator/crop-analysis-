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
- [ ] **Gold Layer:** Analytical Star Schema / Business Views joining crop production, soil nutrients, and climate metrics.
- [ ] **Data Quality & Validation:** Automated reconciliation checks between Bronze and Silver row counts and null distributions.