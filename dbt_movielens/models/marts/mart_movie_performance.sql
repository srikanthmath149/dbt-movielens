{{ config(materialized='table') }}
-- Purpose: provide per-movie rating summaries for ranking and performance analysis.
SELECT
    m.movie_id, -- Movie identifier for joining to other movie models.
    m.title, -- Movie title for reporting.
    m.release_year, -- Parsed release year for reporting and filtering.
    m.genres, -- Pipe-delimited movie genres for reporting and filtering.
    COUNT(f.rating_event_key) AS rating_count, -- Number of rating events recorded for the movie.
    ROUND(AVG(f.rating), 3) AS average_rating, -- Mean rating, rounded to three decimal places.
    MEDIAN(f.rating) AS median_rating, -- Middle rating value, robust to outliers.
    COUNT(DISTINCT f.user_id) AS unique_raters -- Number of distinct users who rated the movie.
FROM {{ ref('dim_movie') }} m
LEFT JOIN {{ ref('fact_ratings') }} f USING (movie_id)
GROUP BY 1,2,3,4
