-- scanning missing fields from various columns and filling them - standardizing data
SELECT *
FROM layoffs_staging
WHERE location IS NULL
OR location = ''

-- location filled from https://pitchbook.com/profiles/company/65156-68#overview
UPDATE layoffs_staging
SET location = 'SF Bay Area'
WHERE company = 'Product Hunt'

SELECT DISTINCT
location
FROM layoffs_staging

-- incorrect labelling here where location is a city outside the US but is labelled in the dataset as United States in the country column
SELECT company, location, country
FROM layoffs_staging
WHERE location LIKE '%Non-U.S.%'
AND country = 'United States';

UPDATE layoffs_staging
SET country = CASE
    WHEN location LIKE 'London%'        THEN 'United Kingdom'
    WHEN location LIKE 'Vancouver%'     THEN 'Canada'
    WHEN location LIKE 'Tel Aviv%'      THEN 'Israel'
    WHEN location LIKE 'Berlin%'        THEN 'Germany'
    WHEN location LIKE 'Singapore%'     THEN 'Singapore'
    WHEN location LIKE 'Toronto%'       THEN 'Canada'
    WHEN location LIKE 'Sydney%'        THEN 'Australia'
    WHEN location LIKE 'Dublin%'        THEN 'Ireland'
    WHEN location LIKE 'Montreal%'      THEN 'Canada'
    WHEN location LIKE 'Mexico City%'   THEN 'Mexico'
    WHEN location LIKE 'Tokyo%'         THEN 'Japan'
    WHEN location LIKE 'Stockholm%'     THEN 'Sweden'
    WHEN location LIKE 'Copenhagen%'    THEN 'Denmark'
    WHEN location LIKE 'Eindhoven%'     THEN 'Netherlands'
    WHEN location LIKE 'Oxford%'        THEN 'United Kingdom'
    WHEN location LIKE 'Melbourne%'     THEN 'Australia'
    WHEN location LIKE 'Dubai%'         THEN 'United Arab Emirates'
    WHEN location LIKE 'Haifa%'         THEN 'Israel'
    WHEN location LIKE 'Chennai%'       THEN 'India'
    WHEN location LIKE 'Selangor%'      THEN 'Malaysia'
    WHEN location LIKE 'Sao Paulo%'     THEN 'Brazil'
    ELSE country
END
WHERE location LIKE '%Non-U.S.%'
AND country = 'United States';

SELECT location, country
FROM layoffs_staging
WHERE location LIKE 'Tel Aviv%'
