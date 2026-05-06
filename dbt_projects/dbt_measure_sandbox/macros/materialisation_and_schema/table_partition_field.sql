{% macro table_partition_field(field, data_type, granularity) %}

{{
    config(
        partition_by = {
            "field": field,
            "data_type": data_type,
            "granularity": granularity
        }
    )
}}

{% endmacro %}
