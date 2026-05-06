{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "linkedin"],
        enabled = var('include_linkedin', false)
    )
}}

WITH stg_linkedin__ad AS (
    SELECT
        'Ad' AS granularity,
        creative_id,
        creative_name,
        creative_type,
        CAST(NULL AS STRING) AS creative_text_uri,
        creative_click_url,
        creative_image,
        insertion_timestamp
    FROM {{ ref('stg_linkedin__ad') }}
),

stg_linkedin__ad_conversion AS (
    SELECT
        'Ad Conversion' AS granularity,
        creative_id,
        creative_name,
        creative_type,
        creative_text_uri,
        creative_click_url,
        creative_image,
        insertion_timestamp
    FROM {{ ref('stg_linkedin__ad_conversion') }}
),

union_ctes AS (

    SELECT * FROM stg_linkedin__ad
    UNION ALL
    SELECT * FROM stg_linkedin__ad_conversion

),

transformations AS (
    SELECT
        base.granularity,
        base.creative_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "creative_name",
            lookup_source_column = "creative_name",
            table_alias = "friendly_names_lookup",
            target_column = "creative_name"
        ) }}
        base.creative_type,
        base.creative_text_uri,
        base.creative_click_url,
        base.creative_image,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "linkedin"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY creative_id
            ORDER BY granularity DESC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
