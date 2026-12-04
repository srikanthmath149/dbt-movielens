{{
  config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='rating_event_key',
    on_schema_change='sync_all_columns'
  )
}}
-- Purpose: store validated rating events with movie and date keys for analysis.
SELECT
    r.rating_event_key, -- Stable key identifying the rating event.
    r.user_id, -- User who submitted the rating.
    r.movie_id, -- Rated movie; matched to the movie dimension.
    TO_NUMBER(TO_CHAR(r.rating_date, 'YYYYMMDD')) AS date_key, -- Date dimension key for the rating event.
    r.rating, -- Rating value submitted by the user.
    r.rated_at, -- Timestamp when the rating was submitted.
    1 AS rating_count -- Additive event count for aggregating rating activity.
FROM {{ ref('stg_ratings') }} r
INNER JOIN {{ ref('dim_movie') }} m USING (movie_id)
{% if is_incremental() %}
  WHERE r.rated_at >= (
    SELECT DATEADD(day, -7, COALESCE(MAX(rated_at), '1970-01-01'::TIMESTAMP_NTZ))
    FROM {{ this }}
  )
{% endif %}
