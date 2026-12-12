-- Netflix titles analysis, MySQL 8
-- Five questions asked against the netflix_titles table (8,807 rows).

-- Q1. How did the number of titles added per year change?
-- Peak: 2019 with 2,016 titles. Sharp growth from 2016, then two years of decline.
SELECT YEAR(STR_TO_DATE(date_added,'%M %d, %Y')) AS add_year, COUNT(*) AS titles_added
FROM netflix_titles WHERE date_added IS NOT NULL
GROUP BY add_year ORDER BY add_year;

-- Q2. Are movies or TV shows growing faster?
-- Movies are the majority every year, but their share fell from 75.0% (2018) to 66.3% (2021).
SELECT YEAR(STR_TO_DATE(date_added,'%M %d, %Y')) AS add_year,
       SUM(type='Movie') AS movies, SUM(type='TV Show') AS tv_shows,
       ROUND(100*SUM(type='Movie')/COUNT(*),1) AS movie_pct
FROM netflix_titles WHERE date_added IS NOT NULL
GROUP BY add_year ORDER BY add_year;

-- Q3. Which countries produce the most titles?
-- US 3,689, India 1,046, UK 806. Egypt ranks 13th with 117.
-- country holds a comma-separated list, so it is split into one row per country.
WITH RECURSIVE seq AS (SELECT 1 AS n UNION ALL SELECT n+1 FROM seq WHERE n<10),
parts AS (
  SELECT TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t.country,',',s.n),',',-1)) AS country
  FROM netflix_titles t JOIN seq s
    ON s.n <= 1 + LENGTH(t.country) - LENGTH(REPLACE(t.country,',',''))
  WHERE t.country IS NOT NULL AND t.country <> ''
)
SELECT country, COUNT(*) AS titles FROM parts WHERE country <> ''
GROUP BY country ORDER BY titles DESC LIMIT 10;

-- Q4. Which genres dominate?
-- International Movies, Dramas and Comedies lead. listed_in holds multiple genres per title.
WITH RECURSIVE seq AS (SELECT 1 AS n UNION ALL SELECT n+1 FROM seq WHERE n<10),
parts AS (
  SELECT TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t.listed_in,',',s.n),',',-1)) AS genre
  FROM netflix_titles t JOIN seq s
    ON s.n <= 1 + LENGTH(t.listed_in) - LENGTH(REPLACE(t.listed_in,',',''))
)
SELECT genre, COUNT(*) AS titles FROM parts
GROUP BY genre ORDER BY titles DESC LIMIT 10;

-- Q5. Has the average movie got shorter?
-- Average length fell from 113.8 minutes (1990s) and 112.1 (2000s) to 96.9 (2010s) and 93.6 (2020s).
SELECT FLOOR(release_year/10)*10 AS decade, COUNT(*) AS movies,
       ROUND(AVG(CAST(SUBSTRING_INDEX(duration,' ',1) AS UNSIGNED)),1) AS avg_minutes
FROM netflix_titles WHERE type='Movie' AND duration LIKE '%min'
GROUP BY decade ORDER BY decade;
