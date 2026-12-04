{{ config(materialized='table') }}
-- Purpose: combine genome and user-entered tags into one dimension with source labels.
SELECT
    tag_id, -- Identifier for the genome tag.
    tag, -- Descriptive text for the tag.
    'GENOME' AS tag_source -- Identifies this row as a genome tag.
FROM {{ ref('stg_genome_tags') }}
UNION ALL
SELECT
    ROW_NUMBER() OVER (ORDER BY LOWER(tag)) + 100000 AS tag_id, -- Generated identifier for a distinct user-entered tag.
    tag, -- Tag text used to describe a movie.
    'USER' AS tag_source -- Identifies this row as a user-entered tag.
FROM (SELECT DISTINCT tag FROM {{ ref('stg_tags') }})
