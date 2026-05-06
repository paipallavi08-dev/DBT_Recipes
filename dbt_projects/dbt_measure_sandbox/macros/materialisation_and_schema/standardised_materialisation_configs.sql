{% macro standardised_materialisation_config(type, strategy) %}

    {%- if strategy -%}

        {{
            config(
                materialized = type,
                incremental_strategy = strategy
            )
        }}

    {%- else -%}

        {{
            config(
                materialized = type
            )
        }}

    {%- endif -%}

{% endmacro %}
