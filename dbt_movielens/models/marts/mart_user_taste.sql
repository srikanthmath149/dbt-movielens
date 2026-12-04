
{{ config(materialized='table') }}

-- Purpose: summarize each user's rating behavior by genre to support preference analysis.
WITH user_genres AS (
    SELECT
        r.USER_ID,
        m.MOVIE_ID,
        TRIM(g.VALUE::STRING) AS GENRE,
        r.RATING

    FROM {{ ref('fact_ratings') }} r

    JOIN {{ ref('dim_movie') }} m
        ON r.MOVIE_ID = m.MOVIE_ID,

    LATERAL FLATTEN(
        INPUT => SPLIT(m.GENRES, '|')
    ) g

    WHERE TRIM(g.VALUE::STRING)
          <> '(no genres listed)'
),

genre_stats AS (
    SELECT
        USER_ID,
        GENRE,
        COUNT(*) AS RATING_COUNT,
        ROUND(AVG(RATING), 2) AS AVG_RATING,
        COUNT_IF(RATING >= 4) AS POSITIVE_RATINGS

    FROM user_genres
    GROUP BY USER_ID, GENRE
)

SELECT
    USER_ID, -- User whose genre preference is summarized.
    GENRE, -- Genre assigned to the rated movie.
    RATING_COUNT, -- Number of ratings the user gave to movies in this genre.
    AVG_RATING, -- User's average rating for this genre.
    POSITIVE_RATINGS, -- Number of this user's genre ratings that are at least 4.

    ROUND(
        100.0 * RATING_COUNT /
        NULLIF(
            SUM(RATING_COUNT) OVER (PARTITION BY USER_ID),
            0
        ),
        2
    ) AS GENRE_PREFERENCE_PERCENTAGE, -- Share of this user's genre ratings represented by this genre.

    ROW_NUMBER() OVER (
        PARTITION BY USER_ID
        ORDER BY AVG_RATING DESC, RATING_COUNT DESC
    ) AS GENRE_RANK -- Rank of this genre for the user by average rating, then rating count.

FROM genre_stats
