{% macro convert_micros(field) %}
    CAST({{ field }} AS NUMERIC) / 1000000
{% endmacro %}
