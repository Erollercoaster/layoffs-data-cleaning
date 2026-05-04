# Layoffs 2022 — PostgreSQL Data Cleaning Project

## Overview
This project performs end-to-end data cleaning on a dataset of global tech company layoffs scraped from various news sources. The goal is to transform the raw, messy dataset into a clean, analysis-ready table using PostgreSQL.

**Dataset:** [Layoffs 2022 — Kaggle](https://www.kaggle.com/datasets/swaptr/layoffs-2022)  
**Tool:** PostgreSQL 18 + VSCode (SQLTools extension)  
**Schema:** 11 columns covering company, location, industry, layoff counts, funding, stage, country, and dates

---

## Project Structure

```
layoffs-data-cleaning/
  ├── data/
  │   └── layoffs.csv               # Raw source data (see Kaggle link above)
  ├── scripts/
  │   ├── 01_create_table.sql       # Table definition and staging setup
  │   ├── 02_explore_data.sql       # Initial data exploration
  │   ├── 03_removing_duplicates.sql # Duplicate detection and removal
  │   ├── 04_fix_data_types.sql     # Type casting and symbol cleanup
  │   ├── 05_handling_null_data.sql # NULL identification and treatment
  │   └── 06_standardizing_data.sql # Value standardization across columns
  └── README.md
```

---

## Workflow

All cleaning was performed on a staging table (`layoffs_staging`) — the raw `layoffs` table was never modified and served as a safety net throughout the process.

```
layoffs            →  raw data, never touched
layoffs_staging    →  all cleaning steps applied here
layoffs_clean      →  final cleaned output, ready for analysis
```

---

## Cleaning Steps

### 1. Table Setup (`01_create_table.sql`)
Defined the table schema to match the exact column order of the source CSV. Columns with special characters (`percentage_laid_off` with `%`, `funds_raised` with `$`) were intentionally imported as `VARCHAR` since PostgreSQL would reject them as numeric types at import time. Type conversion was handled in a later step after the symbols were stripped.

### 2. Data Exploration (`02_explore_data.sql`)
Performed an initial scan of the raw data to understand structure, column types, nullability, and general data quality before making any changes. A staging table was created as a working copy before any cleaning began.

### 3. Duplicate Removal (`03_removing_duplicates.sql`)
Used `ROW_NUMBER() OVER(PARTITION BY ...)` to detect and label duplicate rows. Duplicates were defined as rows sharing the same values across `company`, `location`, `total_laid_off`, `date`, `industry`, `country`, and `funds_raised`.

`date_added DESC` was used as the ordering key to retain the most recently added entry among duplicates, as it is more likely to contain updated or corrected information.

**Why `row_n` was materialized as a physical column:**  
CTEs exist only in memory for the duration of a single query and cannot be reliably referenced in a separate `DELETE` statement. Adding `row_n` as a real column to `layoffs_staging` and populating it via a `ctid`-matched subquery allowed the delete to target specific rows unambiguously.

**Duplicates removed:** 2 rows  
- Beyond Meat (10/14/2022) — same event reported by multiple news sources  
- Cazoo (06/07/2022) — same event reported by multiple news sources  

**Rows reviewed but retained:**
- Oda (11/01/2022) — same date and total but different `country` values (Norway vs Sweden), treated as separate events
- Terminus (05/27/2022) — same date but different `stage` and `funds_raised` values, treated as separate entries

### 4. Data Type Fixes (`04_fix_data_types.sql`)
- `date` and `date_added` converted from `VARCHAR` to `DATE` using `TO_DATE(date, 'MM/DD/YYYY')`
- `percentage_laid_off` stripped of `%` symbol and converted to `DECIMAL(5,2)`
- `funds_raised` stripped of `$` symbol and converted to `DECIMAL(10,2)`

### 5. NULL Handling (`05_handling_null_data.sql`)
- Identified all columns containing `NULL` or empty string values
- `Appsmith` industry updated from `NULL` to `Product` after verifying via Crunchbase that Appsmith is a low-code software product company
- Rows where both `total_laid_off` and `percentage_laid_off` were `NULL` were removed — these rows contain no layoff data and provide no analytical value
- Remaining NULL industry values left as `NULL` where the correct value could not be verified — fabricating values was avoided in favor of data integrity

### 6. Standardization (`06_standardizing_data.sql`)
- Corrected `country` values for rows where `location` contained `Non-U.S.` city tags but `country` was incorrectly set to `United States` — the correct country was derived from the unambiguous city name in the `location` column (e.g. `London` → `United Kingdom`, `Berlin` → `Germany`)
- Rows where `location` contains `Non-U.S.` but `country` is already correctly filled were left unchanged — `Non-U.S.` is a scraper convention, not missing data
- `Product Hunt` location filled in as `SF Bay Area` after researching the company — verified as headquartered in San Francisco

### 7. Final Clean Table
```sql
CREATE TABLE layoffs_clean AS SELECT * FROM layoffs_staging;
```
Once all cleaning steps were complete, `layoffs_clean` was created as a direct copy of the fully cleaned `layoffs_staging` table. This is the final exportable version of the dataset, ready for analysis or further use downstream.

```
layoffs            →  raw data, never touched
layoffs_staging    →  working copy, all cleaning applied here
layoffs_clean      →  final cleaned output, ready for analysis
```

---

## Known Data Quality Issues

| Issue | Column | Decision |
|---|---|---|
| `Non-U.S.` used instead of city name for international offices | `location` | Left as-is — country column is accurate and sufficient for analysis |
| Rows with NULL in both `total_laid_off` and `percentage_laid_off` | Both | Removed — rows with no layoff data provide no analytical value |
| Dataset sourced from multiple news outlets causing near-duplicate entries with slightly differing values | Various | Reviewed case by case — only exact duplicates removed |
| `country` incorrectly set to `United States` for non-US locations | `country` | Corrected using city name as reference |

---

## Key SQL Concepts Applied

- `ROW_NUMBER() OVER(PARTITION BY ... ORDER BY ...)` — duplicate detection and labeling
- `ALTER TABLE ... ALTER COLUMN TYPE ... USING` — in-place type conversion
- `UPDATE ... FROM` — self join pattern for filling NULLs from existing data
- `REPLACE()` — stripping special characters before type casting
- `TO_DATE()` — string to date conversion with explicit format
- `CASE` — conditional bulk updates for country standardization
- CTE materialization pattern — converting temporary CTE results into physical columns for reliable DELETE operations

---

## How to Reproduce

1. Download the dataset from [Kaggle](https://www.kaggle.com/datasets/swaptr/layoffs-2022)
2. Install PostgreSQL and create a database named `layoffs_2022`
3. Run scripts in order from `01_create_table.sql` through `06_standardizing_data.sql`
4. Import `layoffs.csv` via pgAdmin after running `01_create_table.sql`
5. Run `CREATE TABLE layoffs_clean AS SELECT * FROM layoffs_staging` to produce the final cleaned table
