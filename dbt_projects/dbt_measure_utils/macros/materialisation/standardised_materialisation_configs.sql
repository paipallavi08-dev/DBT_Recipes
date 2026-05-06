{% macro standardised_materialisation_config(type, strategy, unique_key) %}

    {%- if strategy == 'insert_overwrite' -%}

        {{
            config(
                materialized = type,
                incremental_strategy = strategy
            )
        }}

    {%- elif strategy == 'merge' -%}

        {{
            config(
                materialized = type,
                incremental_strategy = strategy,
                unique_key = unique_key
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
