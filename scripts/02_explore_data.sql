SELECT *
FROM layoffs
LIMIT 20

SELECT
column_name,
data_type,
is_nullable,
column_default
FROM information_schema.columns
WHERE table_name = 'layoffs'

-- Never work on RAW data
DROP TABLE layoffs_staging;

CREATE TABLE layoffs_staging AS SELECT * FROM layoffs

SELECT * FROM layoffs_staging
LIMIT 20