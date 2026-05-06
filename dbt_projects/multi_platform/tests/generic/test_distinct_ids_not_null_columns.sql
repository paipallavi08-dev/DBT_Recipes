{% test distinct_ids_not_null_columns (model, parent_model, column_name, first_not_null_col, second_not_null_col) %}

    WITH distinct_fct_ids AS (
        SELECT DISTINCT {{ column_name }}
        FROM {{ model }}
    ),

    dim_joined AS (
        SELECT
            distinct_fct_ids.{{ column_name }},
            dim.{{ first_not_null_col }},
            dim.{{ second_not_null_col }}
        FROM distinct_fct_ids
        LEFT JOIN {{ parent_model }} as dim
            ON distinct_fct_ids.{{ column_name }} = dim.{{ column_name }}
    )

    SELECT {{ column_name }}
    FROM dim_joined
    WHERE ({{ first_not_null_col }} IS NULL OR {{ second_not_null_col }} IS NULL)

{% endtest %}
