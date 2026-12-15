# Netflix Titles Dashboard: SQL + Power BI

A portfolio project on the Netflix titles catalogue. I cleaned the raw data in Excel, loaded it into MySQL 8, answered five business questions with SQL, and built a one-page Power BI dashboard on top of the results.

![Netflix dashboard](images/dashboard.png)

## Dataset

The dataset is Netflix's public titles catalogue: **8,807 rows** and 12 columns, covering **6,131 movies** and **2,676 TV shows**. Each row is one title, with its type, director, cast, country, date added, release year, rating, duration and listed genres.

## Workflow

1. **Cleaning (Excel).** Cleaned and standardised the columns in Excel: split and trimmed the text fields, handled blank values, sorted and filtered records, and used IF, SUMIFS, COUNTIFS, VLOOKUP, XLOOKUP and pivot tables. I also fixed a handful of rows where a duration had been recorded in the rating column. Then split the comma-separated `country` and `listed_in` columns into two standalone tables, `netflix_country` and `netflix_genre`, so each country and each genre could be counted on its own.
2. **Analysis (MySQL 8).** Loaded the raw titles file into a `netflix_titles` table, built split views for country and genre, then answered the five questions below with SQL. The queries are in [`sql/queries.sql`](sql/queries.sql) and the table, load and view definitions are in [`sql/setup.sql`](sql/setup.sql).
3. **Dashboard (Power BI).** Connected Power BI to the same tables and built the page shown above: one KPI card, a movie/TV split, titles by release year, titles by rating, the top 10 countries and the top 10 genres. The report file is [`Netflix-Dashboard.pbix`](Netflix-Dashboard.pbix).

## Questions and findings

### 1. How did the number of titles added per year change?

| Year | Titles added |
|---|---|
| 2015 | 82 |
| 2016 | 429 |
| 2017 | 1,188 |
| 2018 | 1,649 |
| 2019 | 2,016 |
| 2020 | 1,879 |
| 2021 (to September) | 1,498 |

Growth accelerated sharply from 2016 and peaked in **2019 at 2,016 titles**, then fell for two years running.

### 2. Are movies or TV shows growing faster?

| Year | Movies | TV shows | Movies % |
|---|---|---|---|
| 2018 | 1,237 | 412 | 75.0 |
| 2019 | 1,424 | 592 | 70.6 |
| 2020 | 1,284 | 595 | 68.3 |
| 2021 (to September) | 993 | 505 | 66.3 |

Movies are the majority in every single year, but their share fell from **75% in 2018 to 66% in 2021**, while TV's share rose from 25% to 34%. TV never overtakes movies in this data.

### 3. Which countries produce the most titles, and where does Egypt rank?

| Country | Titles |
|---|---|
| United States | 3,689 |
| India | 1,046 |
| United Kingdom | 806 |
| Canada | 445 |
| France | 393 |
| Japan | 318 |
| Spain | 232 |
| South Korea | 231 |
| Germany | 226 |
| Mexico | 169 |

The US alone accounts for more than the next three countries combined. **Egypt ranks 13th with 117 titles.**

### 4. Which genres dominate, and does it differ between movies and TV?

| Genre (all titles) | Titles |
|---|---|
| International Movies | 2,752 |
| Dramas | 2,427 |
| Comedies | 1,674 |
| International TV Shows | 1,351 |
| Documentaries | 869 |
| Action & Adventure | 859 |

Split by format:

- **Movies only:** International Movies 2,752, Dramas 2,427, Comedies 1,674.
- **TV only:** International TV Shows 1,351, TV Dramas 763, TV Comedies 581.

The catalogue is driven by international and drama content in both formats. Documentaries are the only genre that shows up strongly for movies but not for TV.

### 5. Has the average movie got shorter?

| Decade | Movies | Avg minutes | Median minutes |
|---|---|---|---|
| 1990s | 241 | 113.8 | 108 |
| 2000s | 677 | 112.1 | 108 |
| 2010s | 4,181 | 96.9 | 97 |
| 2020s | 794 | 93.6 | 97 |

The average movie fell from **113.8 minutes** for 1990s releases and **112.1** for 2000s releases to **96.9** in the 2010s and **93.6** in the 2020s. The whole catalogue averages 99.6 minutes with a median of 98.

## Data caveats

- `date_added` is missing for 10 rows, and the catalogue ends in **September 2021**, so 2021 is a partial year and its counts should not be read as a full year.
- `country` and `director` are missing for a large share of titles. Country counts only cover titles that list a country.
- `listed_in` holds multiple genres per title, so genre counts sum to more than the number of titles.
- This measures **what is on Netflix, not what people watched**. Viewing data is not in this dataset.

## Repository structure

```
.
├── README.md
├── Netflix-Dashboard.pbix
├── data/
│   ├── netflix_clean.csv      # 8,807 cleaned titles
│   ├── netflix_country.csv    # one row per title and country
│   └── netflix_genre.csv      # one row per title and genre
├── images/
│   └── dashboard.png
└── sql/
    ├── setup.sql              # table, CSV load and the country/genre views
    └── queries.sql            # the five queries, with the question above each

```

## Excel

- Cleaned a dataset of 8,807 Netflix titles with 12 variables in Excel: split and trimmed text fields, handled blank values, and sorted and filtered records.
- Analysed the data with IF, SUMIFS, COUNTIFS, VLOOKUP, XLOOKUP and Pivot Tables, then imported the cleaned file into MySQL Workbench.
