{{ config(materialized='table') }}
-- Purpose: store validated movie/genome-tag relevance scores for recommendation and similarity analysis.
SELECT
    g.movie_id, -- Movie associated with the genome tag.
    g.tag_id, -- Genome tag associated with the movie.
    g.relevance -- Strength of the movie/tag association, from 0 to 1.
FROM {{ ref('stg_genome_scores') }} g
INNER JOIN {{ ref('dim_movie') }} m USING (movie_id)
INNER JOIN {{ ref('stg_genome_tags') }} t USING (tag_id)
