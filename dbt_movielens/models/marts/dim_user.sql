{{ config(materialized='table') }}
-- Purpose: provide the set of users present in ratings or user-tag events for consistent joins.
SELECT DISTINCT
    user_id -- User identifier used to join facts and user-level analyses.
FROM (
    SELECT user_id FROM {{ ref('stg_ratings') }}
    UNION
    SELECT user_id FROM {{ ref('stg_tags') }}
)
