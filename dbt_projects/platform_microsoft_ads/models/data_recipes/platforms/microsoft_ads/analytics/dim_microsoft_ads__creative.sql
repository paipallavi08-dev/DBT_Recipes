{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "microsoft_ads"],
        enabled = var('include_microsoft_ads', false)
    )
}}

WITH stg_microsoft_ads__ad_conversion AS (
    SELECT
        creative_id,
        creative_name,
        title_part_1,
        title_part_2,
        title_part_3,
        creative_type,
        creative_headline,
        creative_label,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__ad_conversion') }}
),

pmax_default_creative AS (
    SELECT
        'PMAX Campaign-Microsoft Cross-network-Default Ad' AS creative_id,
        'Default Ad' AS creative_name,
        'NA' AS title_part_1,
        'NA' AS title_part_2,
        'NA' AS title_part_3,
        'NA' AS creative_type,
        'NA' AS creative_headline,
        'NA' AS creative_label,
        CURRENT_TIMESTAMP AS insertion_timestamp
),

union_ctes AS (

    SELECT * FROM stg_microsoft_ads__ad_conversion
    UNION ALL
    SELECT * FROM pmax_default_creative

),

transformations AS (
    SELECT
        base.creative_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "creative_name",
            lookup_source_column = "creative_name",
            table_alias = "friendly_names_lookup",
            target_column = "creative_name"
        ) }}
        base.title_part_1,
        base.title_part_2,
        base.title_part_3,
        base.creative_type,
        base.creative_headline,
        base.creative_label,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "microsoft_ads"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY creative_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
