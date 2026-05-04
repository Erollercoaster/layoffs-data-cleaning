SELECT
  company,
  location,
  total_laid_off,
  date,
  percentage_laid_off,
  industry,
  country,
  funds_raised,
  COUNT(*)
FROM layoffs_staging
GROUP BY company, location, total_laid_off, date, percentage_laid_off, industry, funds_raised, country
HAVING COUNT(*) > 1

-- date_added as an indicator of which row to keep among the duplicates, as it might provide more recent data or updates within the database

WITH duplicate_check AS (
  SELECT *,
  ROW_NUMBER() OVER(
    PARTITION BY company, location, total_laid_off, date, percentage_laid_off, industry, country, funds_raised
    ORDER BY date_added DESC
  ) AS row_n
  FROM layoffs_staging
)

SELECT *
FROM duplicate_check
WHERE row_n > 1

-- add the column
ALTER TABLE layoffs_staging ADD COLUMN row_n INT;

-- materialize row_n as a physical column since CTEs only exist in memory and cannot be reliably referenced in a DELETE statement
UPDATE layoffs_staging ls
SET row_n = subquery.row_n
FROM (
  -- ctid — automatically given to every row by PostgreSQL, tracks where the row physically lives on disk. Not permanent, can change.
    SELECT ctid,
           ROW_NUMBER() OVER(
               PARTITION BY company, location, total_laid_off, 
                            date, industry, country, funds_raised
               ORDER BY date_added DESC
           ) AS row_n
    FROM layoffs_staging
) AS subquery
WHERE ls.ctid = subquery.ctid;

SELECT * FROM layoffs_staging WHERE row_n > 1;

DELETE FROM layoffs_staging WHERE row_n > 1;

-- make sure to drop the column after 

ALTER TABLE layoffs_staging DROP COLUMN row_n;