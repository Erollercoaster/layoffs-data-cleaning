SELECT
 column_name,
 data_type,
 is_nullable,
 column_default
FROM information_schema.columns
WHERE table_name = 'layoffs_staging'

-- 1. date and date_added should be date data type
SELECT 
  TO_DATE(date, 'MM/DD/YYYY') AS date,
  TO_DATE(date_added, 'MM/DD/YYYY') AS date_added
FROM layoffs_staging

ALTER TABLE layoffs_staging
ALTER COLUMN date TYPE DATE
USING TO_DATE(date, 'MM/DD/YYYY');

ALTER TABLE layoffs_staging
ALTER COLUMN date_added TYPE DATE
USING TO_DATE(date_added, 'MM/DD/YYYY');

SELECT *
FROM layoffs_staging
LIMIT 20

SELECT *
FROM layoffs
LIMIT 20

-- 2. percentage_laid_off and funds_raised should be decimal, trim % and $ symbol
SELECT
  REPLACE(percentage_laid_off, '%', '') AS updated_percentage,
  REPLACE(funds_raised, '$', '') AS updated_currency
FROM layoffs_staging

-- (5, 2) so the maximum value could only be 100.00 since we're dealing with percentage
ALTER TABLE layoffs_staging
ALTER COLUMN percentage_laid_off TYPE DECIMAL(5, 2)
USING REPLACE(percentage_laid_off, '%', '')::DECIMAL(5, 2);

ALTER TABLE layoffs_staging
ALTER COLUMN funds_raised TYPE DECIMAL(10,2)
USING REPLACE(funds_raised, '$', '')::DECIMAL(10,2);


