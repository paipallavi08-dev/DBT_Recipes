{{ dbt_measure_utils.standardised_materialisation_config(type = 'view') }}
{% set platforms = get_taxonomy_platforms() %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "multi_platform", "taxonomy"],
        enabled = is_enabled and var('include_taxonomy', false)
    )
}}

{#
    Entity hierarchy prioritization: 
    - 'top_down' - advertiser > campaign > media_buy > creative (default)
    - 'bottom_up' - creative > media_buy > campaign > advertiser
#}

{% set hierarchy_prioritization = var('taxonomy_hierarchy_prioritization', 'top_down') %}

WITH

base_taxonomy AS (
    SELECT

        -- Entity Hierarchy
        entity_hierarchy_id,

        -- Advertiser
        advertiser_id,
        advertiser_name,

        -- Campaign
        campaign_id,
        campaign_name,

        -- Media Buy
        media_buy_id,
        media_buy_name,

        -- Creative
        creative_id,
        creative_name,

        -- Taxonomy
        rule_entity_field,
        rule_taxonomy_label,
        entity_value_segment,

        -- Metadata
        insertion_timestamp

    FROM {{ ref("dim_multi_platform__taxonomy") }}
),

-- Assigns priority ranks to taxonomy rules based on entity hierarchy level, with configurable top-down or bottom-up prioritization
prioritized_taxonomy AS (
    SELECT

        -- Entity Hierarchy
        entity_hierarchy_id,

        -- Advertiser
        advertiser_id,
        advertiser_name,

        -- Campaign
        campaign_id,
        campaign_name,

        -- Media Buy
        media_buy_id,
        media_buy_name,

        -- Creative
        creative_id,
        creative_name,

        -- Taxonomy
        rule_entity_field,
        rule_taxonomy_label,
        entity_value_segment,
        ROW_NUMBER() OVER (
            PARTITION BY entity_hierarchy_id, rule_taxonomy_label
            ORDER BY
                CASE rule_entity_field
                    WHEN 'advertiser_name' THEN 1
                    WHEN 'campaign_name' THEN 2
                    WHEN 'media_buy_name' THEN 3
                    WHEN 'creative_name' THEN 4
                    ELSE 5
                END
                    {% if hierarchy_prioritization == 'bottom_up' %}DESC{% else %}ASC{% endif %}, insertion_timestamp DESC
        ) AS priority_rank,

        -- Metadata
        insertion_timestamp

    FROM base_taxonomy
),

-- Create a pivot table with one row per entity hierarchy and snakecase taxonomy labels as columns
pivoted AS (
    SELECT

        -- Entity Hierarchy
        entity_hierarchy_id,

        -- Advertiser
        advertiser_id,
        advertiser_name,

        -- Campaign
        campaign_id,
        campaign_name,

        -- Media Buy
        media_buy_id,
        media_buy_name,

        -- Creative
        creative_id,
        creative_name,

        -- Taxonomy
        {% set sql_statement %}
            SELECT pascal_label, snake_label FROM {{ ref('sd__multi_platform__taxonomy_mapping') }}
        {% endset %}

        {%- set column_mapping = get_query_results_as_dict(sql_statement) -%}

        {% for row in range(column_mapping.pascal_label|length) %}
        IFNULL(
            MAX(
                CASE
                    WHEN rule_taxonomy_label = '{{ column_mapping.pascal_label[row] }}' AND priority_rank = 1
                    THEN entity_value_segment
                END
            ),
        'NA') AS
            {# If the column is an entity name, add the suffix _taxonomy to the column name to avoid conflicts #}
            {% if column_mapping.snake_label[row] in ['advertiser_name', 'campaign_name', 'media_buy_name', 'creative_name'] %}
                {{ column_mapping.snake_label[row] }}_taxonomy
            {% else %}
                {{ column_mapping.snake_label[row] }}
            {% endif %},
        {% endfor %}

        MAX(insertion_timestamp) AS insertion_timestamp

    FROM prioritized_taxonomy
    {{ dbt_measure_utils.group_by (n = 9) }}

)

SELECT * FROM pivoted
