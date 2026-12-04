{{ config(materialized='table') }}

-- Purpose: find movie pairs with similar user-mean-centered rating patterns for recommendations.
-- Grain: one movie pair where MOVIE_A_ID < MOVIE_B_ID.
-- This pairwise self-join can be expensive on 20M ratings. Benchmark separately.
WITH user_stats AS (
  SELECT USER_ID, AVG(RATING) AS USER_AVG_RATING, COUNT(*) AS USER_RATING_COUNT
  FROM {{ ref('fact_ratings') }}
  GROUP BY USER_ID
),
centered AS (
  SELECT f.USER_ID, f.MOVIE_ID,
         f.RATING - s.USER_AVG_RATING AS CENTERED_RATING
  FROM {{ ref('fact_ratings') }} f
  JOIN user_stats s USING (USER_ID)
  WHERE s.USER_RATING_COUNT <= 500
),
pairs AS (
  SELECT a.MOVIE_ID AS MOVIE_A_ID, b.MOVIE_ID AS MOVIE_B_ID,
         a.CENTERED_RATING AS RATING_A, b.CENTERED_RATING AS RATING_B
  FROM centered a
  JOIN centered b
    ON a.USER_ID=b.USER_ID AND a.MOVIE_ID < b.MOVIE_ID
),
agg AS (
  SELECT MOVIE_A_ID, MOVIE_B_ID, COUNT(*) AS CO_RATING_COUNT,
         SUM(RATING_A*RATING_B) AS DOT_PRODUCT,
         SQRT(SUM(POWER(RATING_A,2))*SUM(POWER(RATING_B,2))) AS NORM_PRODUCT
  FROM pairs
  GROUP BY MOVIE_A_ID, MOVIE_B_ID
)
SELECT
  MOVIE_A_ID, -- First movie in the pair; always lower than MOVIE_B_ID.
  MOVIE_B_ID, -- Second movie in the pair.
  CO_RATING_COUNT, -- Number of users who rated both movies.
  DOT_PRODUCT / NULLIF(NORM_PRODUCT,0) AS COSINE_SIMILARITY -- Similarity of centered rating patterns, from -1 to 1.
FROM agg
WHERE CO_RATING_COUNT >= 3
