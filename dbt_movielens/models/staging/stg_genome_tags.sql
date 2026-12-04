{{ config(materialized='view') }}
-- Purpose: standardize the tag vocabulary used by the MovieLens genome scores.
SELECT
    TAG_ID::NUMBER AS tag_id, -- Genome tag identifier used to join relevance scores.
    TRIM(TAG) AS tag -- Cleaned descriptive name of the genome tag.
FROM {{ source('bronze', 'raw_genome_tags') }}
WHERE TAG_ID IS NOT NULL
