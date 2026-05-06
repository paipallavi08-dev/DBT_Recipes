{% macro extract_page_path(page_path) %}
   SPLIT(split(pagepath, '/')[SAFE_ORDINAL(3)])[SAFE_ORDINAL(1)] AS page_path_level_1,
   SPLIT(split(pagepath, '/')[SAFE_ORDINAL(4)])[SAFE_ORDINAL(1)] AS page_path_level_2,
   SPLIT(split(pagepath, '/')[SAFE_ORDINAL(5)])[SAFE_ORDINAL(1)] AS page_path_level_3,
{% endmacro %}
