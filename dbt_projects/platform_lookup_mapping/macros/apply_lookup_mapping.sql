{%- macro apply_lookup_mapping_fields(lookup_dimension, lookup_source_column, target_column, table_alias = 'lookup_table') %}

    {%- if var('include_lookup_mapping', false) and lookup_dimension != 'Unknown' and lookup_source_column != 'Unknown' -%}
    
        COALESCE({{ table_alias }}.target_value, base.{{ target_column }}) AS {{ target_column }},
        CASE
            WHEN {{ table_alias }}.target_value IS NOT NULL THEN TRUE
            ELSE FALSE
        END AS lookup_applied_flag,

    {%- else -%}

        base.{{ target_column }},
        CAST(FALSE AS BOOLEAN) AS lookup_applied_flag,

    {%- endif -%}
{%- endmacro -%}

{%- macro apply_lookup_mapping_join(lookup_dimension, lookup_source_column, table_alias = 'lookup_table') %}

    {%- if var('include_lookup_mapping', false) and lookup_dimension != 'Unknown' and lookup_source_column != 'Unknown' -%}

        LEFT JOIN {{ ref('dim_lookup_mapping') }} AS {{ table_alias }}
            ON base.{{ lookup_source_column }} = {{ table_alias }}.source_value
            AND {{ table_alias }}.lookup_dimension = '{{ lookup_dimension }}'

    {%- endif -%}

{%- endmacro %}

{% macro apply_lookup_mapping(lookup_dimension, lookup_source_column, target_column) %}

    {# This macro is depreciated and is kept for backwards compatibility for the moment. Once clients have upgrade to reciper ver >= v 1.48.2, this macro should be removed. #}

    {%- if var('include_lookup_mapping', false) %}
    COALESCE(
        (
            SELECT
                lookup_table.target_value
            FROM {{ ref("dim_lookup_mapping") }} AS lookup_table
            WHERE
                {{ lookup_source_column }} = lookup_table.source_value
                AND lookup_table.lookup_dimension = '{{ lookup_dimension }}'
        ), {{ target_column }}
    ) AS {{ target_column }},
    CAST(TRUE AS BOOLEAN) AS lookup_applied_flag,
    {% else -%}
    {{ target_column }},
    CAST(FALSE AS BOOLEAN) AS lookup_applied_flag,
    {%- endif -%}
{% endmacro %}
