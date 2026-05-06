{% macro stage_sources(select=none, select_tag=none, exclude=none, exclude_tag=none) %}

    {% do log('', info = true) %}
    {% if select or select_tag or exclude or exclude_tag %}
        {% set criteria = [] %}
        {% if select %}
            {% do criteria.append('select: ' ~ select) %}
        {% endif %}
        {% if select_tag %}
            {% do criteria.append('select_tag: ' ~ select_tag) %}
        {% endif %}
        {% if exclude %}
            {% do criteria.append('exclude: ' ~ exclude) %}
        {% endif %}
        {% if exclude_tag %}
            {% do criteria.append('exclude_tag: ' ~ exclude_tag) %}
        {% endif %}
        {% do log('Selection Criteria: ' ~ criteria|join(', '), info = true) %}
    {% else %}
        {% do log('No selection criteria provided - no sources will be processed.', info = true) %}
    {% endif %}

    {% set sources_to_stage = sources_to_stage(select, select_tag, exclude, exclude_tag) %}

    {% for node in sources_to_stage %}

        {% set loop_label = loop.index ~ ' of ' ~ loop.length %}
        {% do log(loop_label ~ ' START source ' ~ node.schema ~ '.' ~ node.identifier, info = true) -%}

        {% set run_queue = get_build_plan(node) %}

        {% do log(loop_label ~ ' SKIP', info = true) if run_queue == [] %}

        {% set width = flags.PRINTER_WIDTH %}
        
        {% for q in run_queue %}
        
            {% set q_msg = q|replace('\n','')|replace('begin;','')|trim %}
            {% set q_log = q_msg[:width] ~ '...' if q_msg|length > width else q_msg %}
        
            {% do log(loop_label ~ ' ' ~ q_log, info = true) %}

            {% call statement('runner', fetch_result = True, auto_begin = False) %}
                {{ q }}
            {% endcall %}
            
            {% set runner = load_result('runner') %}
            {% set log_msg = runner['response'] if 'response' in runner.keys() else runner['status'] %}
            {% do log(loop_label ~ ' BQ Response: ' ~ log_msg, info = true) %}

        {% endfor %}

        {% do log(loop_label ~ ' FINISHED', info = true) %}

    {% endfor %}

{% endmacro %}
