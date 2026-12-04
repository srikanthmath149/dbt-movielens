{{ config(materialized='table') }}
-- Purpose: expose each movie metadata version and its validity period for historical analysis.
SELECT
  movie_id, -- Movie identifier shared across versions of the same movie.
  title, -- Movie title for this version of the metadata.
  release_year, -- Release year recorded for this version.
  genres, -- Genre list recorded for this version.
  dbt_scd_id AS movie_version_key, -- Unique key for this historical movie version.
  dbt_valid_from AS valid_from, -- Timestamp when this version became valid.
  dbt_valid_to AS valid_to, -- Timestamp when this version stopped being valid; null for the current version.
  IFF(dbt_valid_to IS NULL, TRUE, FALSE) AS is_current -- Indicates whether this is the current metadata version.
FROM {{ ref('movie_metadata_snapshot') }}
