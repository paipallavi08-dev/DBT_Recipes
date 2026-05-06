{% test column_distinct_values_limit (model, column_name, distinct_values_limit) %}

    SELECT COUNT(DISTINCT {{ column_name }}) as distinct_count
    FROM {{ model }}
    HAVING distinct_count != {{ distinct_values_limit }}

{% endtest %}
