{% macro union_ctes(ctes=[]) %}

    {% for cte in ctes %}
    SELECT * FROM {{ cte }}

    {% if not loop.last -%}
    UNION ALL
    {% endif -%}

    {% endfor %}

{% endmacro %}
