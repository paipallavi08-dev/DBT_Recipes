{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "taxonomy"],
        enabled = var('include_taxonomy', false)
    )
}}

WITH

dwh_taxonomy_rules_validate AS (
    SELECT * FROM {{ ref('dwh_taxonomy_rules_validate') }}
    WHERE 1 = 1
),

-- Split taxonomy rules into individual field positions
split_rules AS (
    SELECT
        -- Source Fields
        rule_platform,
        rule_entity_field,
        rule_entity_id,
        rule_activity_type,
        rule_pattern,
        rule_start_date,
        rule_end_date,
        rule_delimiter,

        -- Validation
        rule_pattern_validation_status,

        -- Split
        value AS rule_taxonomy_label,
        (OFFSET + 1) AS rule_position,

        -- Metadata
        insertion_timestamp

    FROM dwh_taxonomy_rules_validate,
        UNNEST(
            SPLIT(
                rule_pattern,
                rule_delimiter
            )
        ) AS value WITH OFFSET
),

-- Add rule priorities for better matching
rules_with_priority AS (
    SELECT
        *,
        CASE
            WHEN rule_entity_id IS NOT NULL THEN 1  -- EXACT_MATCH
            WHEN rule_entity_id IS NULL AND rule_activity_type IS NOT NULL THEN 2  -- ACTIVITY_DEFAULT
            WHEN rule_entity_id IS NULL AND rule_activity_type IS NULL THEN 3  -- GENERAL_DEFAULT
            ELSE 9  -- FALLBACK
        END AS rule_priority
    FROM split_rules
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'rule_platform',
        'rule_entity_field',
        'rule_entity_id',
        'rule_activity_type',
        'rule_pattern',
        'rule_start_date',
        'rule_end_date',
        'rule_taxonomy_label',
        'rule_position'
        ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_surrogate_key([
        'rule_platform',
        'rule_entity_field',
        'rule_entity_id',
        'rule_activity_type',
        'rule_pattern',
        'rule_start_date',
        'rule_end_date'
        ]) }} AS rule_id,
    *
FROM rules_with_priority
