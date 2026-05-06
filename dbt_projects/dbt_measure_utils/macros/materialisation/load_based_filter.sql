{%- macro load_based_filter(src_date_column, tgt_date_column='event_date') -%}

    {%- if is_incremental() -%}

            {# Set _dbt_max_partition to the maximum date from the target table #}
            {% set query %}
                SELECT 
                    COALESCE(MAX({{ tgt_date_column }}), CURRENT_DATE()) AS max_partition,
                    DATE_ADD(COALESCE(MAX({{ tgt_date_column }}), CURRENT_DATE()), INTERVAL 1 DAY) AS max_partition_plus_1
                FROM {{ this }}
            {% endset %}
    
            {% set results = run_query(query) %}
            {% set _dbt_max_partition = results.columns[0][0] %}
            {% set _dbt_max_partition_plus_1 = results.columns[1][0] %}

        {%- set start_date_value = var('start_date') %}
        {%- set end_date_value = var('end_date') %}
        {% set start_date = start_date_value if start_date_value is not none else _dbt_max_partition %}
        {% set end_date = end_date_value if end_date_value is not none else _dbt_max_partition_plus_1 %}

        AND {{ src_date_column }} >= CAST('{{ start_date }}' AS DATE)
        AND {{ src_date_column }} <= CAST('{{ end_date }}' AS DATE)

    {%- endif -%}

{%- endmacro -%}
