{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "taxonomy"],
        enabled = var('include_taxonomy', false)
    )
}}

WITH

taxonomy_rules AS (
    SELECT * FROM {{ ref('stg_taxonomy_rules') }}
    WHERE 1 = 1
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                rule_platform,
                rule_entity_field,
                rule_entity_id,
                rule_activity_type,
                rule_pattern,
                rule_start_date,
                rule_end_date
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM taxonomy_rules
    QUALIFY row_num = 1
),

validated_rules AS (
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
        CASE

            -- Required field checks
            WHEN rule_pattern IS NULL THEN 'NULL_RULE'
            WHEN rule_delimiter IS NULL THEN 'NULL_DELIMITER'
            WHEN rule_platform IS NULL THEN 'NULL_PLATFORM'
            WHEN rule_entity_field IS NULL THEN 'NULL_FIELD'
            WHEN rule_start_date IS NULL THEN 'NULL_START_DATE'
            WHEN rule_end_date IS NULL THEN 'NULL_END_DATE'

            -- Empty/whitespace checks
            WHEN TRIM(rule_pattern) = '' THEN 'EMPTY_RULE'
            WHEN TRIM(rule_delimiter) = '' THEN 'EMPTY_DELIMITER'

            -- Date logic validation
            WHEN rule_start_date > rule_end_date THEN 'INVALID_DATE_RANGE'

            ELSE 'VALID'

        END AS rule_pattern_validation_status,

        -- Metadata
        insertion_timestamp

    FROM dedup
),

-- Platform-specific entity field mapping
mapped_entity_fields AS (
    SELECT
        -- Source Fields
        validated_rules.rule_platform,
        COALESCE(
            mapping.logical_field_name,
            validated_rules.rule_entity_field
        ) AS rule_entity_field,
        validated_rules.rule_entity_id,
        validated_rules.rule_activity_type,
        validated_rules.rule_pattern,
        validated_rules.rule_start_date,
        validated_rules.rule_end_date,
        validated_rules.rule_delimiter,
        validated_rules.rule_pattern_validation_status,

        -- Metadata
        validated_rules.insertion_timestamp

    FROM validated_rules
        LEFT JOIN {{ ref('stg_platform_entity_field_mapping') }} AS mapping
            ON
                validated_rules.rule_platform = mapping.rule_platform
                AND validated_rules.rule_entity_field = mapping.rule_entity_field
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'rule_platform',
        'rule_entity_field',
        'rule_entity_id',
        'rule_activity_type',
        'rule_pattern',
        'rule_start_date',
        'rule_end_date'
        ]) }} AS unique_identifier_key,
    *
FROM mapped_entity_fields
