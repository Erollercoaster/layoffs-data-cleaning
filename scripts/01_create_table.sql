DROP TABLE IF EXISTS layoffs;

CREATE TABLE layoffs (
    company             VARCHAR(100),
    location            VARCHAR(100),
    total_laid_off      DECIMAL(10,2),
    date                VARCHAR(20),
    percentage_laid_off VARCHAR(10),
    industry            VARCHAR(100),
    source              TEXT,
    stage               VARCHAR(50),
    funds_raised        VARCHAR(20),
    country             VARCHAR(100),
    date_added          VARCHAR(20)
);