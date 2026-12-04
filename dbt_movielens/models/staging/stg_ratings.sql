{{ config(materialized='view') }}
-- Purpose: validate and deduplicate raw ratings before they feed fact tables and analytics.
WITH ranked AS (
    SELECT
        USER_ID::NUMBER AS user_id,
        MOVIE_ID::NUMBER AS movie_id,
        RATING::FLOAT AS rating,
        TO_TIMESTAMP_NTZ(TIMESTAMP) AS rated_at,
        TO_DATE(TO_TIMESTAMP_NTZ(TIMESTAMP)) AS rating_date,
        MD5(CONCAT(USER_ID, '|', MOVIE_ID, '|', TIMESTAMP)) AS rating_event_key,
        ROW_NUMBER() OVER (
            PARTITION BY USER_ID, MOVIE_ID, TIMESTAMP
            ORDER BY RATING DESC
        ) AS row_num
    FROM {{ source('bronze', 'raw_ratings') }}
    WHERE USER_ID IS NOT NULL AND MOVIE_ID IS NOT NULL
      AND RATING BETWEEN 0.5 AND 5
      AND TIMESTAMP IS NOT NULL
)
SELECT
    user_id, -- User who submitted the rating.
    movie_id, -- Movie being rated.
    rating, -- Validated rating value.
    rated_at, -- Timestamp when the rating was submitted.
    rating_date, -- Calendar date of the rating, used for date-based joins.
    rating_event_key -- Stable identifier for this user/movie/timestamp event.
FROM ranked WHERE row_num = 1
