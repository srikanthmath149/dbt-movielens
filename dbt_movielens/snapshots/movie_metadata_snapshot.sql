{% snapshot movie_metadata_snapshot %}
{{
  config(
    target_database='MOVIELENS_DEV_DB',
    target_schema='MOVIELENS_SNAPSHOTS',
    unique_key='movie_id',
    strategy='check',
    check_cols=['title', 'release_year', 'genres']
  )
}}
SELECT
  movie_id,
  title,
  release_year,
  genres
FROM {{ ref('stg_movies') }}
{% endsnapshot %}
