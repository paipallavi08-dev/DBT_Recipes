{% test not_null_conditional (model, column_name, conditional_column) %}

    SELECT {{ column_name }}
    FROM {{ model }}
    WHERE
        {{ conditional_column }} IS NOT NULL
        AND {{ column_name }} IS NULL

{% endtest %}
