{% macro create_source_table(source_node) %}

    {%- set columns = source_node.columns.values() -%}
    {%- set external = source_node.external -%}
    {%- set partitions = external.partitions -%}
    
    CREATE OR REPLACE TABLE {{source(source_node.source_name, source_node.name)}}
        {%- if columns -%}(
            {% for column in columns %}
                {%- set column_quoted = adapter.quote(column.name) if column.quote else column.name %}
                `{{column_quoted}}` {{column.data_type}} {% if column.description -%} OPTIONS (description = "{{ column.description }}") {% endif %}
                {{- ',' if not loop.last -}}
            {%- endfor -%}
        )
        {% endif %}
        {% if partitions %}
            PARTITION BY
            {%- for partition in partitions %}
                {{ partition.name }} {{',' if not loop.last}}
            {%- endfor -%}
        {% endif %}
        OPTIONS (
            description = "",
            labels=[("source", "generate_standard_source_schema")]
        )
{% endmacro %}
