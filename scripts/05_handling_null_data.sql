SELECT *
FROM layoffs_staging
WHERE industry = ''
OR industry IS NULL

SELECT DISTINCT
industry
FROM layoffs_staging

-- need to update the industry of appsmith from NULL into product after researching the company

UPDATE layoffs_staging
SET industry = 'Product'
WHERE company = 'Appsmith'
AND industry IS NULL

SELECT *
FROM layoffs_staging
WHERE company = 'Appsmith'

-- scan for null values that the database has no use for at all, if total_laid_off and percentage_laid_off are NULL

SELECT *
FROM layoffs_staging
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL

DELETE
FROM layoffs_staging
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL