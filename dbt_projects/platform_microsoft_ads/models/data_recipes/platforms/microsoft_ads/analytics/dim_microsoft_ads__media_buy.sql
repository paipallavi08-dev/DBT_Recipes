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
        '1_Ad Conversion' AS granularity,
        media_buy_id,
        media_buy_name,
        media_buy_status,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__ad_conversion') }}
),

stg_microsoft_ads__keyword_conversion AS (
    SELECT
        '2_Keyword Conversion' AS granularity,
        media_buy_id,
        media_buy_name,
        media_buy_status,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__keyword_conversion') }}
),

stg_microsoft_ads__adgroup__age_gender AS (
    SELECT
        '3_Age Gender' AS granularity,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_status,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__adgroup__age_gender') }}
),

pmax_default_media_buy AS (
    SELECT
        '4_PMAX Default' AS granularity,
        'PMAX Campaign-Microsoft Cross-network-Default Media Buy' AS media_buy_id,
        'Default Media Buy' AS media_buy_name,
        'NA' AS media_buy_status,
        CURRENT_TIMESTAMP AS insertion_timestamp
),

union_ctes AS (

    SELECT * FROM stg_microsoft_ads__ad_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__keyword_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__adgroup__age_gender
    UNION ALL
    SELECT * FROM pmax_default_media_buy

),

transformations AS (
    SELECT
        base.granularity,
        base.media_buy_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "media_buy_name",
            lookup_source_column = "media_buy_name",
            table_alias = "friendly_names_lookup",
            target_column = "media_buy_name"
        ) }}
        base.media_buy_status,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "microsoft_ads"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
