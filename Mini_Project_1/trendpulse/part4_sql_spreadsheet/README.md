# Part 4 — SQL & Spreadsheet Analysis

## Run

Install dependencies with `pip install -r requirements.txt`, then run **Restart and Run All** on `part4_sql_spreadsheet.ipynb`. The notebook reads only this Part's `data/` files and writes `categories_clean.csv`, `videos.csv`, `trending_records.csv`, and `trendpulse_briefing.xlsx` into `data/`. On Windows with Microsoft Excel installed, run `python build_excel_pivot.py` afterward; it adds and verifies the native PivotTable and recalculates formulas. The workbook is intentionally not an Excel Table because Excel rejected the generated table object; the records remain sorted and have an AutoFilter.

Open `trendpulse_mysql.sql` in MySQL Workbench. Run the schema section first, edit the three `LOAD DATA LOCAL INFILE` paths to the absolute paths on your computer, enable local infile loading if Workbench requests it, load the CSVs, then run the query section. The SQL defines three related tables with primary and foreign keys and contains examples of filtering, ordering, limits, distinct values, aliases, grouping/HAVING, and INNER/LEFT/RIGHT joins. The notebook also performs local SQL-compatible checks so query results can be compared without requiring a MySQL service.

## Workbook design

The workbook contains sorted/filterable trending records, a category lookup sheet, formula cells for category lookup, per-country `COUNTIF`, total `SUM`, average-view `AVERAGE`, and an `AVERAGEIF` for Music views, a named range (`ViewRange`) used in an average formula, and a top-10%-of-views conditional-formatting rule. Run `python build_excel_pivot.py` after the notebook on Windows with Excel installed to create and save a native PivotTable on `PivotSummary`: category in Rows, country in Columns, and average views in Values. The helper also recalculates formulas and prints the cross-check values. The workbook uses a regular filtered range rather than an Excel Table; the records sheet is still sorted descending by views and filterable.

## Data provenance

The supplied LMS archive identifies its records as synthetic instructor-reference data, despite having the same column schema and more than 40,000 rows. The workbook and SQL outputs are reproducible demonstrations over that sample, not findings about actual YouTube. Replace the supplied files with authentic course-provided records before making real-world claims.

## Table counts and query output

The notebook removes duplicate `(country, video_id, trending_date)` rows and writes these CSV tables:

| Table | Rows |
|---|---:|
| categories | 17 |
| videos (one row per video ID) | 14,699 |
| trending_records (one row per country/video/day) | 46,000 |

The results below are the executed, offline SQLite-compatible query outputs from the notebook. The full MySQL statements are in [`trendpulse_mysql.sql`](trendpulse_mysql.sql); these results are **not represented as a MySQL Workbench run**.

### Q1 — Top ten US records (WHERE, ORDER BY, LIMIT, aliases)

```sql
SELECT video_id, country, views AS view_count, likes AS like_count
FROM trending_records WHERE country = 'US' ORDER BY views DESC LIMIT 10;
```

| video_id | country | view_count | like_count |
|---|---|---:|---:|
| HPG-bd_JLxn | US | 129229245 | 5964932 |
| yd4LMLxXzWE | US | 119711498 | 6795138 |
| HPG-bd_JLxn | US | 109129467 | 5037172 |
| Nc1MUQvmyWO | US | 97553795 | 3371264 |
| yd4LMLxXzWE | US | 97342335 | 5525406 |
| HPG-bd_JLxn | US | 90679797 | 4185576 |
| Nc1MUQvmyWO | US | 83611280 | 2889439 |
| h5eHGd1GiiS | US | 82623566 | 4064707 |
| yd4LMLxXzWE | US | 80368655 | 4561935 |
| HPG-bd_JLxn | US | 70261074 | 3243094 |

### Q2 — Distinct countries

```sql
SELECT DISTINCT country FROM trending_records ORDER BY country;
```

Output: `GB`, `IN`, `US`.

### Q3 — Category averages above 100,000 (GROUP BY and HAVING)

```sql
SELECT c.category_name, COUNT(*) AS appearances, AVG(r.views) AS average_views
FROM trending_records r
INNER JOIN videos v ON v.video_id = r.video_id
INNER JOIN categories c ON c.category_id = v.category_id
GROUP BY c.category_id, c.category_name
HAVING AVG(r.views) > 100000 ORDER BY average_views DESC;
```

| category_name | appearances | average_views |
|---|---:|---:|
| Music | 10,310 | 3,190,950.48 |
| Entertainment | 12,270 | 901,025.65 |
| Comedy | 3,258 | 603,475.66 |
| Film & Animation | 2,297 | 577,974.02 |
| People & Blogs | 3,804 | 551,234.12 |
| Gaming | 2,057 | 509,664.94 |
| Sports | 1,921 | 374,978.16 |
| Education | 1,645 | 362,716.27 |
| Science & Technology | 1,562 | 356,350.41 |
| Pets & Animals | 913 | 349,748.60 |
| Howto & Style | 1,825 | 299,684.77 |
| News & Politics | 2,422 | 283,794.75 |
| Autos & Vehicles | 1,007 | 279,692.67 |
| Travel & Events | 709 | 229,117.71 |

### Q4 — INNER JOIN record details

```sql
SELECT r.country, r.trending_date, v.title, c.category_name, r.views
FROM trending_records r
INNER JOIN videos v ON v.video_id = r.video_id
INNER JOIN categories c ON c.category_id = v.category_id
ORDER BY r.views DESC LIMIT 10;
```

| country | trending_date | title | category | views |
|---|---|---|---|---:|
| GB | 2018-01-05 | Lena Ortiz - Monsoon (Live) | Music | 360760164 |
| GB | 2018-01-27 | The Hollow Pines - Phones (Official Video) WATCH | Music | 343297002 |
| GB | 2018-01-04 | Lena Ortiz - Monsoon (Live) | Music | 286714357 |
| GB | 2018-01-26 | The Hollow Pines - Phones (Official Video) WATCH | Music | 282812154 |
| GB | 2017-12-24 | Rook & Vale - Phones (Official Video) WATCH | Music | 255362869 |
| GB | 2018-01-03 | Lena Ortiz - Monsoon (Live) | Music | 236275528 |
| GB | 2018-01-25 | The Hollow Pines - Phones (Official Video) WATCH | Music | 230704137 |
| GB | 2018-01-02 | Lena Ortiz - Monsoon (Live) | Music | 210747294 |
| GB | 2017-12-23 | Rook & Vale - Phones (Official Video) WATCH | Music | 200444300 |
| GB | 2018-01-24 | The Hollow Pines - Phones (Official Video) WATCH | Music | 181785943 |

INNER JOIN is appropriate because this report requires a matching video and category label for each output record.

### Q5 — LEFT JOIN all categories to videos

```sql
SELECT c.category_id, c.category_name, COUNT(v.video_id) AS video_count
FROM categories c LEFT JOIN videos v ON v.category_id = c.category_id
GROUP BY c.category_id, c.category_name ORDER BY c.category_id;
```

| category_id | category_name | video_count |
|---:|---|---:|
| 1 | Film & Animation | 829 |
| 2 | Autos & Vehicles | 415 |
| 10 | Music | 1,883 |
| 15 | Pets & Animals | 395 |
| 17 | Sports | 797 |
| 19 | Travel & Events | 328 |
| 20 | Gaming | 767 |
| 22 | People & Blogs | 1,331 |
| 23 | Comedy | 1,129 |
| 24 | Entertainment | 3,387 |
| 25 | News & Politics | 1,381 |
| 26 | Howto & Style | 743 |
| 27 | Education | 654 |
| 28 | Science & Technology | 660 |
| 29 | Nonprofits & Activism | 0 |
| 30 | Movies | 0 |
| 43 | Shows | 0 |

LEFT JOIN is correct because all lookup categories must remain visible, including the three without videos.

### Q6 — RIGHT JOIN integrity check

```sql
SELECT v.video_id, v.category_id, c.category_name
FROM categories c RIGHT JOIN videos v ON v.category_id = c.category_id
WHERE c.category_id IS NULL;
```

Output: zero rows (empty result). RIGHT JOIN preserves each video while searching for an unmatched category; none are found.

### Q7 — Channels with at least five distinct trending videos

```sql
SELECT v.channel_title, COUNT(DISTINCT v.video_id) AS trending_video_count,
       SUM(r.views) AS total_recorded_views
FROM videos v INNER JOIN trending_records r ON r.video_id = v.video_id
GROUP BY v.channel_title
HAVING COUNT(DISTINCT v.video_id) >= 5
ORDER BY trending_video_count DESC, total_recorded_views DESC LIMIT 5;
```

| channel_title | trending_video_count | total_recorded_views |
|---|---:|---:|
| UltimateUnboxing65 | 524 | 963541520 |
| QuietChallenge75 | 466 | 5669763684 |
| OfficialReview41 | 457 | 1361332444 |
| InsaneReaction46 | 321 | 1113523128 |
| Brand NewChallenge45 | 302 | 1188082657 |

### Q8 — Distinct country/category pairs

```sql
SELECT DISTINCT r.country, c.category_name
FROM trending_records r
INNER JOIN videos v ON v.video_id = r.video_id
INNER JOIN categories c ON c.category_id = v.category_id
ORDER BY r.country, c.category_name LIMIT 10;
```

| country | category_name |
|---|---|
| GB | Autos & Vehicles |
| GB | Comedy |
| GB | Education |
| GB | Entertainment |
| GB | Film & Animation |
| GB | Gaming |
| GB | Howto & Style |
| GB | Music |
| GB | News & Politics |
| GB | People & Blogs |

### Q9 — Country row counts and averages

```sql
SELECT country, COUNT(*) AS trending_record_count, ROUND(AVG(views), 2) AS average_views
FROM trending_records GROUP BY country ORDER BY country;
```

| country | trending_record_count | average_views |
|---|---:|---:|
| GB | 15,000 | 1,584,041.32 |
| IN | 15,000 | 952,100.76 |
| US | 16,000 | 1,013,904.38 |

Cross-checks: Q9 reports **15,000 GB records** and **16,000 US records**; after Excel recalculation the workbook formulas in `Summary!B7` and `Summary!B6` report the same counts. The SQL average for Music is **3,190,950.48 views**; the workbook formula in `Summary!B14` computes the same value using `AVERAGEIF` over the looked-up category names. Running `build_excel_pivot.py` prints these workbook values and verifies the native PivotTable, filter, conditional formatting, and named range.