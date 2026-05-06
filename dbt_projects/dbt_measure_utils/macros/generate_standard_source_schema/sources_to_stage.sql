{% macro sources_to_stage(select=none, select_tag=none, exclude=none, exclude_tag=none) %}

    {% set sources_to_stage = [] %}
    {% set source_nodes = graph.sources.values() if graph.sources else [] %}
    {% set excluded_sources = [] %}
    
    {# Parse selection parameters once outside the loop for better performance #}
    {% set select_list = _parse_selection_param(select) %}
    {% set select_tag_list = _parse_selection_param(select_tag) %}
    {% set exclude_list = _parse_selection_param(exclude) %}
    {% set exclude_tag_list = _parse_selection_param(exclude_tag) %}

    {% for node in source_nodes %}

        {% if not '*' in node.identifier and not (node.external.skip_source_schema_creation|lower == 'true') %}
            
            {# Determine if node matches selection criteria #}
            {% set has_match = false %}

            {# Cartesian product: node matches if ANY (tag AND source) combination is true #}
            {% if select_list|length > 0 and select_tag_list|length > 0 %}

                {% set cartesian_matches = [] %}

                {% for tag in select_tag_list %}
                    {% if _node_has_tag(node, tag) %}
                        {% for src in select_list %}
                            {% if _node_matches_source(node, src) %}
                                {% do cartesian_matches.append(tag ~ ':' ~ src) %}
                            {% endif %}
                        {% endfor %}
                    {% endif %}
                {% endfor %}

                {% set has_match = cartesian_matches|length > 0 %}

            {# Only source selection #}
            {% elif select_list|length > 0 and select_tag_list|length == 0 %}

                {% set source_matches = [] %}

                {% for src in select_list %}
                    {% if _node_matches_source(node, src) %}
                        {% do source_matches.append(src) %}
                    {% endif %}
                {% endfor %}

                {% set has_match = source_matches|length > 0 %}

            {# Only tag selection #}
            {% elif select_tag_list|length > 0 %}

                {% set tag_matches = [] %}

                {% for tag in select_tag_list %}
                    {% if _node_has_tag(node, tag) %}
                        {% do tag_matches.append(tag) %}
                    {% endif %}
                {% endfor %}

                {% set has_match = tag_matches|length > 0 %}

            {% endif %}

            {# Apply exclusions - takes precedence over any matches #}
            {% if has_match and (exclude_list|length > 0 or exclude_tag_list|length > 0) %}
                {% set exclude_matches = [] %}

                {% for exclude_pattern in exclude_list %}
                    {% if _node_matches_source(node, exclude_pattern) %}
                        {% do exclude_matches.append(exclude_pattern) %}
                    {% endif %}
                {% endfor %}

                {% for exclude_tag in exclude_tag_list %}
                    {% if _node_has_tag(node, exclude_tag) %}
                        {% do exclude_matches.append(exclude_tag) %}
                    {% endif %}
                {% endfor %}

                {% if exclude_matches|length > 0 %}
                    {% set has_match = false %}
                    {% do excluded_sources.append(node) %}
                {% endif %}

            {% endif %}

            {% if has_match %}
                {% do sources_to_stage.append(node) %}
            {% endif %}

        {% endif %}

    {% endfor %}

    {# Logging #}
    {% do log('Total sources matched : ' ~ sources_to_stage|length, info = true) %}
    {% do log('Total sources excluded: ' ~ excluded_sources|length, info = true) %}
    {% do log('', info = true) %}

    {% do return(sources_to_stage) %}

{% endmacro %}


{# Helper Macros #}

{% macro _parse_selection_param(param) %}
    {# Parse selection parameters (string/list/none) into consistent list format #}
    {% if param is none %}
        {% set result = [] %}
    {% elif param is iterable and param is not string %}
        {% set result = param %}
    {% else %}
        {% set result = param.split(' ') if param else [] %}
    {% endif %}
    {% do return(result) %}
{% endmacro %}

{% macro _node_matches_source(node, source_pattern) %}
    {# Check if node matches source pattern (exact name or source.table format) #}
    {% set matches = false %}
    {% if source_pattern and (source_pattern == node.source_name or ('.' in source_pattern and source_pattern.split('.')[0] == node.source_name and source_pattern.split('.')[1] == node.name)) %}
        {% set matches = true %}
    {% endif %}
    {% do return(matches) %}
{% endmacro %}

{% macro _node_has_tag(node, tag) %}
    {# Check if node has the specified tag #}
    {% set has_tag = false %}
    {% if tag and node.tags is defined and node.tags and tag in node.tags %}
        {% set has_tag = true %}
    {% endif %}
    {% do return(has_tag) %}
{% endmacro %}
