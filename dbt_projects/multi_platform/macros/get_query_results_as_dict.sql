{% macro get_query_results_as_dict(query) %}

{# This is a direct copy of the dbt_utils macro get_query_results_as_dict #}
{# https://github.com/dbt-labs/dbt-utils?tab=readme-ov-file#get_query_results_as_dict-source #}

    {%- call statement('get_query_results', fetch_result=True,auto_begin=false) -%}

        {{ query }}

    {%- endcall -%}

    {% set sql_results={} %}

    {%- if execute -%}
        {% set sql_results_table = load_result('get_query_results').table.columns %}
        {% for column_name, column in sql_results_table.items() %}
            {% do sql_results.update({column_name: column.values()}) %}
        {% endfor %}
    {%- endif -%}

    {{ return(sql_results) }}

{% endmacro %}
