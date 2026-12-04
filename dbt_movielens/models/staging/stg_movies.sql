{{ config(materialized='view') }}
-- Purpose: standardize movie metadata and expose parsed release years and genres.
WITH cleaned AS (
    SELECT
        MOVIE_ID::NUMBER AS movie_id, -- Movie identifier used to join ratings and metadata.
        TRIM(TITLE) AS title, -- Cleaned movie title, including its source release-year text.
        TRY_TO_NUMBER(REGEXP_SUBSTR(TITLE, '\\(([0-9]{4})\\)$', 1, 1, 'e', 1)) AS release_year, -- Year parsed from the end of the title when available.
        GENRES AS genres, -- Pipe-delimited genre list from the source.
        SPLIT(GENRES, '|') AS genre_array -- Genre values as an array for downstream expansion.
    FROM {{ source('bronze', 'raw_movies') }}
    WHERE MOVIE_ID IS NOT NULL
)
SELECT * FROM cleaned
