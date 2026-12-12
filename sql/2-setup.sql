-- Setup: build the working table from the raw Netflix titles CSV, then create the
-- split views used for the country and genre visuals.
--
-- The CSV this loads is the original netflix_titles.csv from the public Netflix
-- titles dataset. data/netflix_clean.csv in this repo is the cleaned export of
-- the same titles (dates as YYYY-MM-DD, duration split into a minutes column),
-- which is what Power BI reads.

USE netflix;

CREATE TABLE netflix_titles (
  show_id VARCHAR(10),
  type VARCHAR(10),
  title VARCHAR(300),
  director VARCHAR(500),
  cast TEXT,
  country VARCHAR(300),
  date_added VARCHAR(50),
  release_year INT,
  rating VARCHAR(20),
  duration VARCHAR(20),
  listed_in VARCHAR(300),
  description TEXT
);

-- The file path below is local to my machine. Change it to wherever you saved
-- netflix_titles.csv; MySQL only reads from the directory in secure_file_priv.
LOAD DATA INFILE '<path to netflix_titles.csv on your machine>'
INTO TABLE netflix_titles
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Where MySQL is allowed to read files from, and a row count to confirm the load.
show variables like "secure_file_priv";

select count(*)
from netflix.netflix_titles;

-- Helper table used to split the comma-separated country and listed_in columns.
CREATE TABLE IF NOT EXISTS nums (n INT PRIMARY KEY);
INSERT IGNORE INTO nums VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10);

CREATE OR REPLACE VIEW v_netflix_clean AS
SELECT show_id, type, title, director, `cast`, country,
       STR_TO_DATE(date_added,'%M %d, %Y') AS date_added,
       release_year, rating,
       CASE WHEN type='Movie' THEN CAST(SUBSTRING_INDEX(duration,' ',1) AS UNSIGNED) END AS minutes,
       listed_in, description
FROM netflix_titles;

CREATE OR REPLACE VIEW v_netflix_country AS
SELECT t.show_id, TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t.country,',',n.n),',',-1)) AS country
FROM netflix_titles t JOIN nums n
  ON n.n <= 1 + LENGTH(t.country) - LENGTH(REPLACE(t.country,',',''))
WHERE t.country IS NOT NULL AND t.country <> '';

CREATE OR REPLACE VIEW v_netflix_genre AS
SELECT t.show_id, TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t.listed_in,',',n.n),',',-1)) AS genre
FROM netflix_titles t JOIN nums n
  ON n.n <= 1 + LENGTH(t.listed_in) - LENGTH(REPLACE(t.listed_in,',',''));
