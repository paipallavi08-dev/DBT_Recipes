{#
    Macro: generate_taxonomy_delivery_model

    Purpose: 
        Macro that generates a standardized taxonomy delivery model for advertising platforms.
        This macro is defined once so it can be reused across multiple platforms, ensuring consistency and reducing code duplication.

    Parameters:
        - taxonomy_rules_platform: The platform name to filter taxonomy rules (e.g., 'meta_ads', 'google_ads')
        - entity_hierarchy_source: The reference to the platform's entity hierarchy model

    Usage:
        {{ generate_taxonomy_delivery_model(
            taxonomy_rules_platform = 'meta_ads',
            entity_hierarchy_source = 'dim_facebook_ads__entity_hierarchy'
        ) }}

    Recommendation: Use --depends_on in the calling model to force dependencies due to ref's in macro.
#}

{% macro generate_taxonomy_delivery_model(taxonomy_rules_platform, entity_hierarchy_source) %}

WITH

taxonomy_rules AS (
    SELECT
        rule_id,
        unique_identifier_key AS rule_split_id,
        rule_entity_field,
        rule_entity_id,
        rule_activity_type,
        rule_priority,
        rule_delimiter,
        rule_taxonomy_label,
        rule_position
    FROM {{ ref('dim_taxonomy_rules_split') }}
    WHERE
        1 = 1
        AND LOWER(rule_platform) = LOWER('{{ taxonomy_rules_platform }}')
        AND LOWER(rule_pattern_validation_status) = 'valid'
),

entity_hierarchy AS (
    SELECT
        entity_hierarchy_id,
        advertiser_id,
        advertiser_name,
        campaign_id,
        campaign_name,
        media_buy_id,
        media_buy_name,
        creative_id,
        creative_name
    FROM {{ ref(entity_hierarchy_source) }}
),

-- Create entity-value pairs for processing
entity_values AS (
    SELECT
        'advertiser_name' AS entity_field,
        eh.advertiser_name AS entity_value,
        eh.*
    FROM entity_hierarchy AS eh
    WHERE eh.advertiser_name IS NOT NULL

    UNION ALL

    SELECT
        'campaign_name' AS entity_field,
        eh.campaign_name AS entity_value,
        eh.*
    FROM entity_hierarchy AS eh
    WHERE eh.campaign_name IS NOT NULL

    UNION ALL

    SELECT
        'media_buy_name' AS entity_field,
        eh.media_buy_name AS entity_value,
        eh.*
    FROM entity_hierarchy AS eh
    WHERE eh.media_buy_name IS NOT NULL

    UNION ALL

    SELECT
        'creative_name' AS entity_field,
        eh.creative_name AS entity_value,
        eh.*
    FROM entity_hierarchy AS eh
    WHERE eh.creative_name IS NOT NULL
),

-- Match rules to each entity field and rank by priority
matched_rules AS (
    SELECT
        ev.*,
        tr.rule_id,
        tr.rule_split_id,
        tr.rule_entity_id,
        tr.rule_activity_type,
        tr.rule_priority,
        tr.rule_delimiter,
        tr.rule_taxonomy_label,
        tr.rule_position,
        DENSE_RANK() OVER (
            PARTITION BY
                ev.entity_hierarchy_id,
                ev.entity_field
            ORDER BY
                tr.rule_priority ASC NULLS LAST
        ) AS rule_rank
    FROM entity_values AS ev
        INNER JOIN taxonomy_rules AS tr
            ON
                ev.entity_field = tr.rule_entity_field
                AND (
                    tr.rule_entity_id IS NULL
                    OR tr.rule_entity_id = (
                        CASE
                            WHEN ev.entity_field = 'advertiser_name' THEN ev.advertiser_id
                            WHEN ev.entity_field = 'campaign_name' THEN ev.campaign_id
                            WHEN ev.entity_field = 'media_buy_name' THEN ev.media_buy_id
                            WHEN ev.entity_field = 'creative_name' THEN ev.creative_id
                        END
                    )
                )
),

-- Split entity values into segments
split_segments AS (
    SELECT
        mr.*,
        segment AS entity_value_segment,
        (OFFSET + 1) AS segment_position
    FROM matched_rules AS mr,
        UNNEST(SPLIT(mr.entity_value, mr.rule_delimiter)) AS segment WITH OFFSET
    WHERE
        1 = 1
        AND mr.rule_rank = 1  -- Only use the highest priority rule
),

-- Final output with matched taxonomy labels
final_taxonomy AS (
    SELECT

        -- Entity Hierarchy
        entity_hierarchy_id,

        -- Advertiser
        advertiser_id,
        advertiser_name,

        -- Campaign
        campaign_id,
        campaign_name,

        -- Media buy
        media_buy_id,
        media_buy_name,

        -- Creative
        creative_id,
        creative_name,

        -- Rule
        rule_id,
        rule_split_id,

        -- Taxonomy
        entity_field AS rule_entity_field,
        rule_position,
        rule_taxonomy_label,
        entity_value_segment,

        -- Metadata
        CURRENT_TIMESTAMP() AS insertion_timestamp

    FROM split_segments
    WHERE
        1 = 1
        AND segment_position = rule_position  -- Only include segments that match the rule position
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'rule_entity_field',
        'rule_taxonomy_label'
    ]) }} AS unique_identifier_key,
    *
FROM final_taxonomy

{% endmacro %}
