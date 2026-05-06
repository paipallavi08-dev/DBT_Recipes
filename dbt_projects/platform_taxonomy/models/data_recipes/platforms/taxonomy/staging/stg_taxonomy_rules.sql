{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "taxonomy"],
        enabled = var('include_taxonomy', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_taxonomy', 'raw_taxonomy_naming_convention_rules_*') }}
),

transformations AS (

    SELECT

        CAST(platform AS STRING) AS rule_platform,
        CAST(field AS STRING) AS rule_entity_field,
        CAST(id AS STRING) AS rule_entity_id,
        CAST(activity_type AS STRING) AS rule_activity_type,
        CAST(rule AS STRING) AS rule_pattern,

        -- Parse dates: tries YYYYMMDD format first, then DD/MM/YYYY format
        -- Handles: YYYYMMDD, YYYY-MM-DD, YYYY/MM/DD, DD/MM/YYYY, DD-MM-YYYY
        COALESCE(
            SAFE.PARSE_DATE("%Y%m%d", REPLACE(REPLACE(start_date, "-", ""), "/", "")),
            SAFE.PARSE_DATE("%d/%m/%Y", REPLACE(start_date, "-", "/"))
        ) AS rule_start_date,
        COALESCE(
            SAFE.PARSE_DATE("%Y%m%d", REPLACE(REPLACE(end_date, "-", ""), "/", "")),
            SAFE.PARSE_DATE("%d/%m/%Y", REPLACE(end_date, "-", "/"))
        ) AS rule_end_date,

        CAST(delimiter AS STRING) AS rule_delimiter,

        table_suffix AS table_suffix

    FROM source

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
        'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
