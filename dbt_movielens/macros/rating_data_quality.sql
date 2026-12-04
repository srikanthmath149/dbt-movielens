{% macro assert_valid_rating_range(model_name) %}
  SELECT COUNT(*) AS invalid_rating_rows
  FROM {{ ref(model_name) }}
  WHERE rating < 0.5 OR rating > 5
{% endmacro %}
