{%- macro apply_friendly_names_fields(lookup_dimension, lookup_source_column, table_alias, target_column) %}

    {%- set data_mapping_enabled = var('include_data_mapping_report_friendly_names', false) -%}

    {%- if data_mapping_enabled and lookup_dimension != 'Unknown' and lookup_source_column != 'Unknown' -%}
    
        base.{{ target_column }},
        COALESCE({{ table_alias }}.target_value, base.{{ target_column }}) AS {{ target_column }}_harmonised,

    {%- else -%}

        base.{{ target_column }},
        base.{{ target_column }} AS {{ target_column }}_harmonised,

    {%- endif -%}
{%- endmacro -%}

{%- macro apply_friendly_names_join(lookup_dimension, lookup_source_column, table_alias, platform) %}

    {%- set data_mapping_enabled = var('include_data_mapping_report_friendly_names', false) -%}

    {%- if data_mapping_enabled and lookup_dimension != 'Unknown' and lookup_source_column != 'Unknown' -%}

        LEFT JOIN {{ ref('dim_data_mapping__report_friendly_names') }} AS {{ table_alias }}
            ON base.{{ lookup_source_column }} = {{ table_alias }}.source_value
            AND {{ table_alias }}.lookup_dimension = '{{ lookup_dimension }}'
            AND {{ table_alias }}.platform = '{{ platform }}'

    {%- endif -%}

{%- endmacro %}
