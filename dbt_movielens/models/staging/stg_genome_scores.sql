{{ config(materialized='view') }}
-- Purpose: validate movie-to-genome-tag relevance values for downstream fact analysis.
SELECT
    MOVIE_ID::NUMBER AS movie_id, -- Movie associated with the relevance score.
    TAG_ID::NUMBER AS tag_id, -- Genome tag associated with the relevance score.
    RELEVANCE::FLOAT AS relevance -- Strength of the movie/tag association, from 0 to 1.
FROM {{ source('bronze', 'raw_genome_scores') }}
WHERE MOVIE_ID IS NOT NULL AND TAG_ID IS NOT NULL
  AND RELEVANCE BETWEEN 0 AND 1
