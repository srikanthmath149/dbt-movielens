# Gold model grains

- `DIM_MOVIE`: one row per movie ID.
- `DIM_USER`: one row per anonymous MovieLens user ID.
- `DIM_DATE`: one row per calendar date in the observed rating/tag range.
- `DIM_TAG`: one row per genome tag plus a generated row per distinct user tag. `TAG_SOURCE` distinguishes them.
- `FACT_RATINGS`: one row per deduplicated user/movie/timestamp rating event.
- `FACT_TAGS`: one row per user-applied tag event.
- `FACT_MOVIE_GENOME`: one row per movie/genome-tag relevance score.
- `MART_MOVIE_PERFORMANCE`: one row per movie with rating metrics.

Fact tables use natural dimension IDs as foreign-key-like columns. For a production warehouse, consider surrogate keys and explicit referential-integrity tests.
