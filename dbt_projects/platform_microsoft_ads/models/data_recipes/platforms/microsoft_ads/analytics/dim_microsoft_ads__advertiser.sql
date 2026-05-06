{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "microsoft_ads"],
        enabled = var('include_microsoft_ads', false)
    )
}}

WITH

stg_microsoft_ads__ad_conversion AS (
    SELECT
        '1_Ad Conversion' AS granularity,
        advertiser_id,
        advertiser_name,
        account_number,
        advertiser_status,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__ad_conversion') }}
),

stg_microsoft_ads__campaign_conversion AS (
    SELECT
        '2_Campaign Conversion' AS granularity,
        advertiser_id,
        advertiser_name,
        account_number,
        advertiser_status,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__campaign_conversion') }}
),

stg_microsoft_ads__keyword_conversion AS (
    SELECT
        '3_Keyword Conversion' AS granularity,
        advertiser_id,
        advertiser_name,
        account_number,
        advertiser_status,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__keyword_conversion') }}
),

stg_microsoft_ads__adgroup__age_gender AS (
    SELECT
        '4_Age Gender' AS granularity,
        advertiser_id,
        advertiser_name,
        CAST(NULL AS STRING) AS account_number,
        CAST(NULL AS STRING) AS advertiser_status,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__adgroup__age_gender') }}
),

union_ctes AS (

    SELECT * FROM stg_microsoft_ads__ad_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__campaign_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__keyword_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__adgroup__age_gender

),

transformations AS (
    SELECT
        base.granularity,
        base.advertiser_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "advertiser_name",
            lookup_source_column = "advertiser_name",
            table_alias = "friendly_names_lookup",
            target_column = "advertiser_name"
        ) }}
        base.account_number,
        base.advertiser_status,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "advertiser_name",
        lookup_source_column = "advertiser_name",
        table_alias = "friendly_names_lookup",
        platform = "microsoft_ads"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
