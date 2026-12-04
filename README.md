# online-learning-lakeflow-pipeline

# Online Learning Enrollment Analytics Platform 🎓📊
**Databricks Medallion Architecture | Lakeflow Spark Declarative Pipelines | SQL**

## Executive Summary
This project builds a batch data pipeline using **Databricks Lakeflow Spark Declarative Pipelines** to ingest, clean, and analyze 1,283 course enrollment records. The pipeline transforms messy raw CSV data into business-ready Gold tables and a 3-page Databricks AI/BI dashboard.

## Pipeline Architecture
- **Bronze (Raw):** Ingests CSV data from Unity Catalog Volume with metadata (`source_file`, `loaded_at`).
- **Silver (Clean & Rejected):** Standardizes strings, deduplicates enrollments (`SELECT DISTINCT` / `ROW_NUMBER`), handles missing values, flags invalid progress (`< 0` or `> 100`) and negative prices into a rejected view.
- **Gold (Business Aggregations):** Produces summaries by month, category, course, channel, and data quality metrics.

## Key Results & Data Quality Reconciliation
- **Bronze Input Rows:** 1,283
- **Clean Silver Rows:** 1,241
- **Rejected Rows:** 19
- **Duplicates Removed:** 23
- **Reconciliation Passed:** `Yes` (`1,283 = 1,241 + 19 + 23`)
- **Email Normalization:** Standardizing emails to lowercase resolved duplicate learner identity issues, reducing double-counted learner counts.

## Tech Stack
- **Platform:** Databricks (Unity Catalog, SQL Warehouse, AI/BI Dashboards)
- **Engine:** Lakeflow Spark Declarative Pipelines (SQL Materialized Views & Streaming Tables)
- **Data Quality:** Delta Live Tables Expectations (`EXPECT ... ON VIOLATION DROP ROW`)

## Visuals
![Overview Dashboard](assets/overview_dashboard.png)
