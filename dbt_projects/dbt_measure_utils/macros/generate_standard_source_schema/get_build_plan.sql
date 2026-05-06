{% macro get_build_plan(source_node) %}

    {% set build_plan = [] %}
    
    {% set old_relation = adapter.get_relation(
        database = source_node.database,
        schema = source_node.schema,
        identifier = source_node.identifier
    ) %}
    
    {% set create_or_replace = (old_relation is none or (var('ext_full_refresh', false) and not (source_node.external.skip_source_schema_creation_full_refresh|lower == 'true'))) %}

    {% if create_or_replace %}
        {% set build_plan = build_plan + [
            create_source_table(source_node)
        ] %}
    {% else %}
        {% set build_plan = build_plan %}
    {% endif %}

    {% do return(build_plan) %}

{% endmacro %}
