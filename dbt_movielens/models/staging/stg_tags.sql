{{ config(materialized='view') }}
-- Purpose: standardize user-applied tags and expose event dates for downstream analysis.
SELECT
    USER_ID::NUMBER AS user_id, -- User who applied the tag.
    MOVIE_ID::NUMBER AS movie_id, -- Movie the user tagged.
    TRIM(TAG) AS tag, -- Cleaned user-entered tag text.
    TO_TIMESTAMP_NTZ(TIMESTAMP) AS tagged_at, -- Timestamp when the tag was applied.
    TO_DATE(TO_TIMESTAMP_NTZ(TIMESTAMP)) AS tag_date -- Calendar date when the tag was applied.
FROM {{ source('bronze', 'raw_tags') }}
WHERE USER_ID IS NOT NULL AND MOVIE_ID IS NOT NULL AND TAG IS NOT NULL
