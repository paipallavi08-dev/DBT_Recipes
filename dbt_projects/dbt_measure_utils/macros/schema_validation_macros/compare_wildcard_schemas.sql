{% macro analyse_wildcard_table_consistency(select=none) %}
    {# 
    Macro to analyze consistency of wildcard table schemas and partitioning in BigQuery.

    This macro identifies wildcard table patterns and checks if all tables matching
    each pattern have consistent schemas and partitioning configurations.

    Returns: Logs analysis results showing consistent vs inconsistent patterns

    # Example usage:
    dbt run-operation analyse_wildcard_table_consistency \
    --profile validation_data \
    --target sandbox \
    --vars '{
        "subunit": "validation_data"
    }'

    # With selection:
    dbt run-operation analyse_wildcard_table_consistency \
    --args "select: source_name.table_name" \
    --profile validation_data \
    --target sandbox \
    --vars '{
    "subunit": "validation_data"
    }'

    #}

{# Initialize variables and get source nodes #}
{% set wildcard_tables = [] %}
{% set source_nodes = sources_to_stage(select) if select else (graph.sources.values() if graph.sources else []) %}
{% set target_schema = 'bq_cgh_mp_' ~ var('subunit', 'shared') ~ '_source' %}

{% if select %}
    {% do log('Selection Criteria: ' ~ select, info=true) %}
{% else %}
    {% do log('No selection criteria - all enabled sources.', info=true) %}
{% endif %}

{# Find all wildcard tables in the target schema #}
{% for node in source_nodes %}
    {% if '*' in node.identifier and target_schema in node.schema %}
        {% do wildcard_tables.append({
            'table_name': node.name,
            'schema': node.schema,
            'database': node.database
        }) %}
    {% endif %}
{% endfor %}

{# Handle case when no wildcard tables found #}
{% if wildcard_tables|length == 0 %}
    {% do log('No wildcard tables found in ' ~ target_schema, info=true) %}
{% else %}
    {% do log('Found ' ~ wildcard_tables|length ~ ' wildcard tables to analyze', info=true) %}
    
    {# Build and execute combined query for all patterns #}
    {% set combined_query %}
    with all_patterns as (
        {% for table in wildcard_tables %}
            {% set base_pattern = table.table_name.replace('*', '') %}
            {% set escaped_pattern = base_pattern.replace('_', '\\\\_') %}
            {% set actual_schema = table.schema.replace('{{ var(\'subunit\') }}', var('subunit', 'shared')) %}
            
            select 
                '{{ base_pattern }}' as pattern,
                t.table_name,
                string_agg(
                    concat(t.column_name, ':', t.data_type)
                    order by t.column_name
                ) as schema_fingerprint,
                coalesce(
                    case 
                        when tab.ddl like '%PARTITION BY DATE%' then 'DATE_PARTITIONED'
                        else 'NOT_PARTITIONED'
                    end,
                    'UNKNOWN'
                ) as partition_info
            from `{{ table.database }}.{{ actual_schema }}.INFORMATION_SCHEMA.COLUMNS` t
            left join `{{ table.database }}.{{ actual_schema }}.INFORMATION_SCHEMA.TABLES` tab
                on tab.table_name = t.table_name
            where t.table_name like '{{ escaped_pattern }}%'
            group by t.table_name, tab.ddl
            {% if not loop.last %}union all{% endif %}
        {% endfor %}
    )
    select * from all_patterns
    {% endset %}
    
    {% do log('Running combined query for all patterns...', info=true) %}
    {% set results = run_query(combined_query) %}
    
    {# Group results by pattern for analysis #}
    {% set pattern_results = {} %}
    
    {% for row in results.rows %}
        {% set pattern = row[0] %}
        {% set table_name = row[1] %}
        {% set fingerprint = row[2] %}
        {% set partition_info = row[3] %}
        
        {# Initialize pattern entry if not exists #}
        {% if pattern not in pattern_results %}
            {% do pattern_results.update({pattern: {'tables': [], 'fingerprints': [], 'partition_info': []}}) %}
        {% endif %}
        
        {# Add table, fingerprint, and partition status to pattern results #}
        {% do pattern_results[pattern]['tables'].append(table_name) %}
        {% do pattern_results[pattern]['fingerprints'].append(fingerprint) %}
        {% do pattern_results[pattern]['partition_info'].append(partition_info) %}
    {% endfor %}
    
    {# Analyze schema and partitioning consistency for each pattern #}
    {% set consistent_patterns = [] %}
    {% set inconsistent_patterns = [] %}
    {% set inconsistent_partitioning = [] %}
    
    {% for pattern, data in pattern_results.items() %}
        {# Count unique schema fingerprints and partition statuses for this pattern #}
        {% set unique_fingerprints = data['fingerprints']|unique|list %}
        {% set unique_partition_info = data['partition_info']|unique|list %}
        
        {# Categorize pattern based on schema consistency #}
        {% if unique_fingerprints|length == 1 %}
            {% do consistent_patterns.append(pattern) %}
            {% do log('✅ ' ~ pattern ~ ' - Consistent schema (' ~ data['tables']|length ~ ' tables)', info=true) %}
        {% else %}
            {% do inconsistent_patterns.append(pattern) %}
            {% do log('⚠️  ' ~ pattern ~ ' - Inconsistent schema (' ~ data['tables']|length ~ ' tables, ' ~ unique_fingerprints|length ~ ' unique schemas)', info=true) %}
        {% endif %}
        
        {# Check partitioning consistency #}
        {% if unique_partition_info|length > 1 %}
            {% do inconsistent_partitioning.append(pattern) %}
        {% endif %}
    {% endfor %}
    
    {# Output analysis results #}
    {% do log('', info=true) %}
    {% do log('Summary:', info=true) %}
    {% do log('Total patterns: ' ~ wildcard_tables|length, info=true) %}
    {% do log('Consistent schemas: ' ~ consistent_patterns|length, info=true) %}
    {% do log('Inconsistent schemas: ' ~ inconsistent_patterns|length, info=true) %}
    {% do log('Inconsistent partitioning: ' ~ inconsistent_partitioning|length, info=true) %}
    
    {# Show inconsistent schemas if any found #}
    {% if inconsistent_patterns|length > 0 %}
        {% do log('', info=true) %}
        {% do log('⚠️  Inconsistent schemas:', info=true) %}
        {% for pattern in inconsistent_patterns %}
            {% do log('  - ' ~ pattern, info=true) %}
        {% endfor %}
    {% endif %}
    
    {# Show inconsistent partitioning if any found #}
    {% if inconsistent_partitioning|length > 0 %}
        {% do log('', info=true) %}
        {% do log('⚠️  Inconsistent partitioning:', info=true) %}
        {% for pattern in inconsistent_partitioning %}
            {% do log('  - ' ~ pattern, info=true) %}
        {% endfor %}
    {% endif %}
    
    {% do log('', info=true) %}
    {% do log('Analysis complete!', info=true) %}
{% endif %}

{% endmacro %} 
