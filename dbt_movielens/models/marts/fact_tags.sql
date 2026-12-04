{{
  config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='tag_event_key',
    on_schema_change='sync_all_columns'
  )
}}
-- Purpose: store user-applied tag events with date and tag dimension keys for analysis.
SELECT
    MD5(CONCAT(t.user_id, '|', t.movie_id, '|', t.tag, '|', TO_VARCHAR(t.tagged_at))) AS tag_event_key, -- Stable key identifying this tag event.
    t.user_id, -- User who applied the tag.
    t.movie_id, -- Movie that received the tag.
    TO_NUMBER(TO_CHAR(t.tag_date, 'YYYYMMDD')) AS date_key, -- Date dimension key for the tag event.
    d.tag_id, -- Tag dimension key when the text matches a known tag.
    t.tag, -- User-entered tag text.
    t.tagged_at, -- Timestamp when the tag was applied.
    1 AS tag_count -- Additive event count for aggregating tag activity.
FROM {{ ref('stg_tags') }} t
LEFT JOIN {{ ref('dim_tag') }} d
  ON d.tag_source = 'USER' AND d.tag = t.tag
{% if is_incremental() %}
  WHERE t.tagged_at >= (
    SELECT DATEADD(day, -7, COALESCE(MAX(tagged_at), '1970-01-01'::TIMESTAMP_NTZ))
    FROM {{ this }}
  )
{% endif %}
