-- TrendPulse schema and query set for MySQL 8+
-- Generate the three CSVs by running part4_sql_spreadsheet.ipynb first.
-- Replace each LOAD DATA path with the absolute path on your machine.

DROP DATABASE IF EXISTS trendpulse;
CREATE DATABASE trendpulse CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE trendpulse;

CREATE TABLE categories (
    category_id INT NOT NULL,
    category_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (category_id),
    UNIQUE KEY uq_categories_name (category_name)
);

CREATE TABLE videos (
    video_id VARCHAR(32) NOT NULL,
    title TEXT NOT NULL,
    channel_title VARCHAR(255) NOT NULL,
    category_id INT NULL,
    publish_time DATETIME NULL,
    PRIMARY KEY (video_id),
    CONSTRAINT fk_videos_category FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
);

CREATE TABLE trending_records (
    record_id BIGINT NOT NULL,
    video_id VARCHAR(32) NOT NULL,
    country CHAR(2) NOT NULL,
    trending_date DATE NOT NULL,
    views BIGINT NOT NULL,
    likes BIGINT NOT NULL,
    dislikes BIGINT NOT NULL,
    comment_count BIGINT NOT NULL,
    PRIMARY KEY (record_id),
    UNIQUE KEY uq_video_country_day (video_id, country, trending_date),
    CONSTRAINT fk_trending_video FOREIGN KEY (video_id)
        REFERENCES videos(video_id),
    CONSTRAINT chk_views_nonnegative CHECK (views >= 0),
    CONSTRAINT chk_likes_nonnegative CHECK (likes >= 0),
    CONSTRAINT chk_dislikes_nonnegative CHECK (dislikes >= 0),
    CONSTRAINT chk_comments_nonnegative CHECK (comment_count >= 0)
);

-- Workbench may require local_infile to be enabled. Use forward slashes in paths.
LOAD DATA LOCAL INFILE 'C:/replace/with/your/path/part4_sql_spreadsheet/data/categories_clean.csv'
INTO TABLE categories
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@category_id, @category_name)
SET category_id = NULLIF(@category_id, ''), category_name = @category_name;

LOAD DATA LOCAL INFILE 'C:/replace/with/your/path/part4_sql_spreadsheet/data/videos.csv'
INTO TABLE videos
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(video_id, title, channel_title, @category_id, @publish_time)
SET category_id = NULLIF(@category_id, ''),
    publish_time = STR_TO_DATE(NULLIF(@publish_time, ''), '%Y-%m-%d %H:%i:%s');

LOAD DATA LOCAL INFILE 'C:/replace/with/your/path/part4_sql_spreadsheet/data/trending_records.csv'
INTO TABLE trending_records
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(record_id, video_id, country, @trending_date, views, likes, dislikes, comment_count)
SET trending_date = STR_TO_DATE(@trending_date, '%Y-%m-%d');

-- Record loaded row counts.
SELECT 'categories' AS table_name, COUNT(*) AS row_count FROM categories;
SELECT 'videos' AS table_name, COUNT(*) AS row_count FROM videos;
SELECT 'trending_records' AS table_name, COUNT(*) AS row_count FROM trending_records;

-- 1. WHERE, ORDER BY, LIMIT and aliases: ten most-viewed US appearances.
SELECT video_id, country, views AS view_count, likes AS like_count
FROM trending_records
WHERE country = 'US'
ORDER BY views DESC
LIMIT 10;

-- 2. DISTINCT country values.
SELECT DISTINCT country FROM trending_records ORDER BY country;

-- 3. GROUP BY, aggregate functions and HAVING.
SELECT c.category_name, COUNT(*) AS appearances, AVG(r.views) AS average_views
FROM trending_records r
INNER JOIN videos v ON v.video_id = r.video_id
INNER JOIN categories c ON c.category_id = v.category_id
GROUP BY c.category_id, c.category_name
HAVING AVG(r.views) > 100000
ORDER BY average_views DESC;

-- 4. INNER JOIN: only records with matching video and category dimensions.
SELECT r.country, r.trending_date, v.title, c.category_name, r.views
FROM trending_records r
INNER JOIN videos v ON v.video_id = r.video_id
INNER JOIN categories c ON c.category_id = v.category_id
ORDER BY r.views DESC
LIMIT 10;

-- 5. LEFT JOIN: show every lookup category, including categories with no videos.
SELECT c.category_id, c.category_name, COUNT(v.video_id) AS video_count
FROM categories c
LEFT JOIN videos v ON v.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_id;

-- 6. RIGHT JOIN: preserve every video when checking for a missing lookup row.
-- The foreign key should make this an empty result; it is an integrity check.
SELECT v.video_id, v.category_id, c.category_name
FROM categories c
RIGHT JOIN videos v ON v.category_id = c.category_id
WHERE c.category_id IS NULL;

-- 7. Channels with at least five distinct trending videos.
SELECT v.channel_title, COUNT(DISTINCT v.video_id) AS trending_video_count,
       SUM(r.views) AS total_recorded_views
FROM videos v
INNER JOIN trending_records r ON r.video_id = v.video_id
GROUP BY v.channel_title
HAVING COUNT(DISTINCT v.video_id) >= 5
ORDER BY trending_video_count DESC, total_recorded_views DESC
LIMIT 5;

-- 8. Distinct categories and countries represented in the records.
SELECT DISTINCT r.country, c.category_name
FROM trending_records r
INNER JOIN videos v ON v.video_id = r.video_id
INNER JOIN categories c ON c.category_id = v.category_id
ORDER BY r.country, c.category_name
LIMIT 10;

-- 9. Row-count check by country for SQL/spreadsheet cross-check.
SELECT country, COUNT(*) AS trending_record_count,
       ROUND(AVG(views), 2) AS average_views
FROM trending_records
GROUP BY country
ORDER BY country;
