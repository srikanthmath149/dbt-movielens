{{ config(materialized='table') }}
-- Provides a shared calendar for rating and tag analysis, so reports can group
-- events consistently by date, week, month, quarter, and year.
WITH bounds AS (
    SELECT
        LEAST(
            COALESCE(r.min_rating_date, t.min_tag_date),
            COALESCE(t.min_tag_date, r.min_rating_date)
        ) AS min_date,
        GREATEST(
            COALESCE(r.max_rating_date, t.max_tag_date),
            COALESCE(t.max_tag_date, r.max_rating_date)
        ) AS max_date
    FROM (
        SELECT MIN(rating_date) AS min_rating_date,
               MAX(rating_date) AS max_rating_date
        FROM {{ ref('stg_ratings') }}
    ) r
    CROSS JOIN (
        SELECT MIN(tag_date) AS min_tag_date,
               MAX(tag_date) AS max_tag_date
        FROM {{ ref('stg_tags') }}
    ) t
),
dates AS (
    SELECT DATEADD(day, SEQ4(), (SELECT min_date FROM bounds))::DATE AS date_day
    FROM TABLE(GENERATOR(ROWCOUNT => 10000))
)
SELECT
    TO_NUMBER(TO_CHAR(date_day, 'YYYYMMDD')) AS date_key, -- Compact key for joining facts to this date.
    date_day, -- Calendar date represented by this row.
    YEAR(date_day) AS year, -- Calendar year used for annual grouping.
    QUARTER(date_day) AS quarter, -- Calendar quarter (1-4) used for quarterly grouping.
    MONTH(date_day) AS month, -- Calendar month number (1-12).
    MONTHNAME(date_day) AS month_name, -- Month label for reports and charts.
    DAY(date_day) AS day_of_month, -- Day number within the month (1-31).
    DAYOFWEEKISO(date_day) AS day_of_week, -- ISO weekday number (Monday=1 through Sunday=7).
    DAYNAME(date_day) AS day_name, -- Weekday label for reports and charts.
    WEEKOFYEAR(date_day) AS week_of_year -- Week number used for weekly grouping.
FROM dates
WHERE date_day <= (SELECT max_date FROM bounds)
