{{ config(materialized='view') }}
-- Purpose: provide external catalog identifiers for linking movies to IMDb and TMDb.
SELECT
    MOVIE_ID::NUMBER AS movie_id, -- MovieLens identifier used to join movie records.
    IMDB_ID::NUMBER AS imdb_id, -- Corresponding IMDb identifier.
    TMDB_ID::NUMBER AS tmdb_id -- Corresponding TMDb identifier.
FROM {{ source('bronze', 'raw_links') }}
WHERE MOVIE_ID IS NOT NULL
