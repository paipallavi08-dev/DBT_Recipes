{% macro compare_defined_vs_actual_schemas(select=none) %}
    {# 
    Macro to compare defined schemas in sources.yml with actual BigQuery table schemas.
    
    This macro identifies wildcard table patterns and compares their defined column schemas
    against the actual schemas in BigQuery to detect mismatches.
    
    Returns: Logs analysis results with detailed comparisons

    # Example usage:
    dbt run-operation compare_defined_vs_actual_schemas \
    --profile validation_data \
    --target sandbox \
    --vars '{
        "subunit": "validation_data"
    }'

    # With selection:
    dbt run-operation compare_defined_vs_actual_schemas \
    --args "select: source_name.table_name" \
    --profile validation_data \
    --target sandbox \
    --vars '{
    "subunit": "validation_data"
    }'

    #}

    {# Configuration and initialization #}
    {% set target_schema = 'bq_cgh_mp_' ~ var('subunit', 'shared') ~ '_source' %}
    {% set wildcard_tables = [] %}
    {% set source_nodes = sources_to_stage(select) if select else (graph.sources.values() if graph.sources else []) %}
    
    {% if select %}
        {% do log('Selection Criteria: ' ~ select, info=true) %}
    {% else %}
        {% do log('No selection criteria - all enabled sources.', info=true) %}
    {% endif %}
    
    {% do log('🔍 Starting schema comparison analysis for schema: ' ~ target_schema, info=true) %}

    {# Extract wildcard table patterns with defined schemas #}
    {% for node in source_nodes %}
        {% if '*' not in node.identifier and target_schema in node.schema and node.columns %}
            {# Check if this table corresponds to a wildcard pattern #}
            {% set base_pattern = node.name %}
            {% if node.name.endswith('_False') %}
                {% set base_pattern = node.name[:-6] %}  {# Remove '_False' suffix #}
            {% elif node.name.endswith('_True') %}
                {% set base_pattern = node.name[:-5] %}  {# Remove '_True' suffix #}
            {% endif %}
            {% set wildcard_pattern = base_pattern ~ '_*' %}
            
            {% do wildcard_tables.append({
                'table_name': wildcard_pattern,
                'base_pattern': base_pattern,
                'schema': node.schema,
                'database': node.database,
                'defined_columns': node.columns
            }) %}
        {% endif %}
    {% endfor %}

    {# Early exit if no tables to analyze #}
    {% if wildcard_tables|length == 0 %}
        {% do log('ℹ️  No wildcard tables with defined schemas found in ' ~ target_schema, info=true) %}
        {% do return() %}
    {% endif %}

    {% do log('📊 Found ' ~ wildcard_tables|length ~ ' wildcard tables to analyze', info=true) %}

    {# Build and execute optimized combined query for all patterns #}
    {% set query_parts = [] %}
    {% for table in wildcard_tables %}
        {% set base_pattern = table.base_pattern %}
        {% set escaped_pattern = base_pattern.replace('_', '\\\\_') %}
        {% set actual_schema = table.schema.replace('{{ var(\'subunit\') }}', var('subunit', 'shared')) %}
        
        {% set table_query %}
        select 
            '{{ base_pattern }}' as pattern,
            t.table_name,
            string_agg(
                concat(t.column_name, ':', t.data_type, ':', coalesce(t.is_nullable, 'NULL'))
                order by t.ordinal_position
            ) as actual_schema_fingerprint,
            count(*) as actual_column_count
        from `{{ table.database }}.{{ actual_schema }}.INFORMATION_SCHEMA.COLUMNS` t
        where t.table_name like '{{ escaped_pattern }}%'
        group by t.table_name
        {% endset %}
        
        {% do query_parts.append(table_query) %}
    {% endfor %}
    
    {% set combined_query %}
    with all_patterns as (
        {{ query_parts|join('\n        union all\n        ') }}
    )
    select * from all_patterns
    order by pattern, table_name
    {% endset %}
    
    {% do log('🔍 Querying BigQuery for actual schemas...', info=true) %}
    {% set results = run_query(combined_query) %}
    
    {% if results is none or results.rows is none %}
        {% do log('❌ Failed to query BigQuery schemas', info=true) %}
        {% do return() %}
    {% endif %}
    
    {# Process and analyze results #}
    {% set pattern_results = {} %}
    {% set matched_definitions = [] %}
    {% set mismatched_definitions = [] %}
    
    {# Group results by pattern #}
    {% for row in results.rows %}
        {% set pattern = row[0] %}
        {% set table_name = row[1] %}
        {% set actual_fingerprint = row[2] %}
        {% set actual_column_count = row[3] %}
        
        {% if pattern not in pattern_results %}
            {% do pattern_results.update({pattern: {
                'tables': [],
                'actual_fingerprints': [],
                'actual_column_counts': [],
                'defined_schema': null
            }}) %}
        {% endif %}
        
        {% do pattern_results[pattern]['tables'].append(table_name) %}
        {% do pattern_results[pattern]['actual_fingerprints'].append(actual_fingerprint) %}
        {% do pattern_results[pattern]['actual_column_counts'].append(actual_column_count) %}
    {% endfor %}
    
    {# Find defined schema for each pattern #}
    {% for table in wildcard_tables %}
        {% set base_pattern = table.base_pattern %}
        {% if base_pattern in pattern_results %}
            {% do pattern_results[base_pattern].update({'defined_schema': table.defined_columns}) %}
        {% endif %}
    {% endfor %}
    
    {# Compare schemas and generate report #}
    {% do log('', info=true) %}
    {% do log('📋 SCHEMA COMPARISON REPORT', info=true) %}
    {% do log('=' * 50, info=true) %}
    
    {% for pattern, data in pattern_results.items() %}
        {% if data.defined_schema %}
            {% set defined_columns = data.defined_schema %}
            {% set unique_fingerprints = data.actual_fingerprints|unique|list %}
            
            {% if unique_fingerprints|length == 0 %}
                {% do log('❌ Pattern ' ~ pattern ~ ': No actual tables found', info=true) %}
            {% else %}
                {# Parse actual schema #}
                {% set actual_schema_str = unique_fingerprints[0] %}
                {% set actual_columns = {} %}
                {% set actual_columns_list = actual_schema_str.split(',') %}
                {% for col_def in actual_columns_list %}
                    {% set parts = col_def.split(':') %}
                    {% if parts|length >= 2 %}
                        {% do actual_columns.update({parts[0]: parts[1]}) %}
                    {% endif %}
                {% endfor %}
                
                {# Create defined schema fingerprint - only column name and data type (normalized to uppercase) #}
                {% set defined_fingerprint = [] %}
                {% for col_name, col_info in defined_columns.items() %}
                    {% do defined_fingerprint.append(col_name ~ ':' ~ col_info.data_type|upper) %}
                {% endfor %}
                {% set defined_fingerprint_str = defined_fingerprint|sort|join(',') %}
                
                {# Create actual schema fingerprint - only column name and data type (already uppercase from BigQuery) #}
                {% set actual_fingerprint = [] %}
                {% set actual_columns_list = actual_schema_str.split(',') %}
                {% for col_def in actual_columns_list %}
                    {% set parts = col_def.split(':') %}
                    {% if parts|length >= 2 %}
                        {% do actual_fingerprint.append(parts[0] ~ ':' ~ parts[1]) %}
                    {% endif %}
                {% endfor %}
                {% set actual_fingerprint_str = actual_fingerprint|sort|join(',') %}
                
                {# Compare fingerprints #}
                {% set is_match = defined_fingerprint_str == actual_fingerprint_str %}
                
                {% if is_match %}
                    {% do matched_definitions.append(pattern) %}
                    {% do log('✅ Pattern ' ~ pattern ~ ': MATCH', info=true) %}
                {% else %}
                    {% do mismatched_definitions.append(pattern) %}
                    
                    {# Detailed comparison for mismatches #}
                    {% do log('', info=true) %}
                    {% do log('❌ Pattern ' ~ pattern ~ ': MISMATCH', info=true) %}
                    {% do log('   📊 Column counts - Defined: ' ~ defined_columns|length ~ ', Actual: ' ~ actual_columns|length, info=true) %}
                    
                    {# Find columns only in defined schema #}
                    {% set defined_only = [] %}
                    {% for col_name, col_info in defined_columns.items() %}
                        {% if col_name not in actual_columns %}
                            {% do defined_only.append(col_name) %}
                        {% endif %}
                    {% endfor %}
                    
                    {# Find columns only in actual schema #}
                    {% set actual_only = [] %}
                    {% for col_name in actual_columns %}
                        {% if col_name not in defined_columns %}
                            {% do actual_only.append(col_name) %}
                        {% endif %}
                    {% endfor %}
                    
                    {# Find columns with different data types #}
                    {% set type_mismatches = [] %}
                    {% for col_name, col_info in defined_columns.items() %}
                        {% if col_name in actual_columns and col_info.data_type|upper != actual_columns[col_name]|upper %}
                            {% do type_mismatches.append({
                                'name': col_name,
                                'defined_type': col_info.data_type,
                                'actual_type': actual_columns[col_name]
                            }) %}
                        {% endif %}
                    {% endfor %}
                    
                    {# Show missing columns #}
                    {% if defined_only|length > 0 %}
                        {% do log('   ❌ Missing in BigQuery:', info=true) %}
                        {% for col_name in defined_only %}
                            {% do log('     - ' ~ col_name, info=true) %}
                        {% endfor %}
                    {% endif %}
                    
                    {# Show extra columns #}
                    {% if actual_only|length > 0 %}
                        {% do log('   ➕ Extra in BigQuery:', info=true) %}
                        {% for col_name in actual_only %}
                            {% do log('     - ' ~ col_name, info=true) %}
                        {% endfor %}
                    {% endif %}
                    
                    {# Show type mismatches #}
                    {% if type_mismatches|length > 0 %}
                        {% do log('   🔄 Type mismatches:', info=true) %}
                        {% for mismatch in type_mismatches %}
                            {% do log('     - ' ~ mismatch.name ~ ': defined=' ~ mismatch.defined_type ~ ', actual=' ~ mismatch.actual_type, info=true) %}
                        {% endfor %}
                    {% endif %}
                {% endif %}
            {% endif %}
        {% else %}
            {% do log('⚠️  Pattern ' ~ pattern ~ ': No defined schema found', info=true) %}
        {% endif %}
    {% endfor %}
    
    {# Final summary #}
    {% do log('', info=true) %}
    {% do log('📊 SUMMARY:', info=true) %}
    {% do log('   Total patterns analyzed: ' ~ wildcard_tables|length, info=true) %}
    {% do log('   ✅ Matched definitions: ' ~ matched_definitions|length, info=true) %}
    {% do log('   ❌ Mismatched definitions: ' ~ mismatched_definitions|length, info=true) %}
    
    {% if matched_definitions|length > 0 %}
        {% do log('', info=true) %}
        {% do log('✅ MATCHED PATTERNS:', info=true) %}
        {% for pattern in matched_definitions %}
            {% do log('   - ' ~ pattern, info=true) %}
        {% endfor %}
    {% endif %}
    
    {% if mismatched_definitions|length > 0 %}
        {% do log('', info=true) %}
        {% do log('❌ MISMATCHED PATTERNS:', info=true) %}
        {% for pattern in mismatched_definitions %}
            {% do log('   - ' ~ pattern, info=true) %}
        {% endfor %}
    {% endif %}
    
    {% do log('', info=true) %}
    {% do log('🏁 Analysis complete!', info=true) %}
{% endmacro %} 
