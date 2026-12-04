{{ config(materialized='table') }}
-- Purpose: provide one row per movie with external catalog identifiers for downstream joins.
SELECT
    m.movie_id, -- MovieLens identifier used to join movie-related facts.
    m.title, -- Cleaned movie title.
    m.release_year, -- Release year parsed from the title when available.
    m.genres, -- Pipe-delimited list of movie genres.
    l.imdb_id, -- IMDb identifier when a source mapping exists.
    l.tmdb_id -- TMDb identifier when a source mapping exists.
FROM {{ ref('stg_movies') }} m
LEFT JOIN {{ ref('stg_links') }} l USING (movie_id)
