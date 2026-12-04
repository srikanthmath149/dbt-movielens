
{{ config(materialized='table') }}

-- Purpose: identify movies gaining rating activity in the latest 30 days versus the prior 30 days.
WITH rating_anchor AS (
    SELECT MAX(RATED_AT)::DATE AS MAX_RATING_DATE
    FROM {{ ref('fact_ratings') }}
),

movie_activity AS (
    SELECT
        r.MOVIE_ID,
        COUNT_IF(
            r.RATED_AT::DATE > DATEADD(day, -30, a.MAX_RATING_DATE)
        ) AS RATINGS_LAST_30_DAYS,

        COUNT_IF(
            r.RATED_AT::DATE <= DATEADD(day, -30, a.MAX_RATING_DATE)
            AND r.RATED_AT::DATE > DATEADD(day, -60, a.MAX_RATING_DATE)
        ) AS RATINGS_PREVIOUS_30_DAYS,

        ROUND(AVG(r.RATING), 2) AS AVERAGE_RATING,
        COUNT(*) AS TOTAL_RATINGS,
        COUNT(DISTINCT r.USER_ID) AS UNIQUE_RATERS

    FROM {{ ref('fact_ratings') }} r
    CROSS JOIN rating_anchor a

    WHERE r.RATED_AT::DATE >
          DATEADD(day, -60, a.MAX_RATING_DATE)

    GROUP BY r.MOVIE_ID
)

SELECT
    m.MOVIE_ID, -- Movie identifier for joining to other movie models.
    m.TITLE, -- Movie title for reporting.
    m.RELEASE_YEAR, -- Parsed release year for reporting and filtering.
    m.GENRES, -- Pipe-delimited movie genres for reporting and filtering.

    a.RATINGS_LAST_30_DAYS, -- Rating events in the most recent 30-day window.
    a.RATINGS_PREVIOUS_30_DAYS, -- Rating events in the 30 days before the latest window.
    a.AVERAGE_RATING, -- Average rating across the analyzed 60-day period.
    a.TOTAL_RATINGS, -- Total rating events across the analyzed 60-day period.
    a.UNIQUE_RATERS, -- Distinct users who rated the movie in the analyzed period.

    ROUND(
        100.0 * (
            a.RATINGS_LAST_30_DAYS -
            a.RATINGS_PREVIOUS_30_DAYS
        ) / NULLIF(a.RATINGS_PREVIOUS_30_DAYS, 0),
        2
    ) AS GROWTH_PERCENTAGE, -- Percent change in recent rating count versus the previous window.

    CASE
        WHEN a.RATINGS_PREVIOUS_30_DAYS = 0
             AND a.RATINGS_LAST_30_DAYS > 0
            THEN 'NEW TREND'
        WHEN a.RATINGS_LAST_30_DAYS >
             a.RATINGS_PREVIOUS_30_DAYS
            THEN 'RISING'
        WHEN a.RATINGS_LAST_30_DAYS <
             a.RATINGS_PREVIOUS_30_DAYS
            THEN 'DECLINING'
        ELSE 'STABLE'
    END AS TREND_STATUS -- Label describing whether recent rating activity is rising, falling, or stable.

FROM movie_activity a
JOIN {{ ref('dim_movie') }} m
    ON m.MOVIE_ID = a.MOVIE_ID

WHERE a.RATINGS_LAST_30_DAYS > 0
