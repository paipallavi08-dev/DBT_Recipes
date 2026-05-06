{% macro filter_if_all_null_or_zero(columns) %}
    (
        NOT (
            {% for col in columns %}
                COALESCE({{ col }}, 0) = 0
                {%- if not loop.last %} AND {% endif %}
            {% endfor %}
        )
    )
{% endmacro %}
