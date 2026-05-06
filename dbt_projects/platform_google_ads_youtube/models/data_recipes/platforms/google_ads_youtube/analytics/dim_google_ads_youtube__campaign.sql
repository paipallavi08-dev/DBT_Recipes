{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads_youtube"],
        enabled = var('include_google_ads_youtube', false)
    )
}}

WITH google_ads_youtube__ad_video AS (
    SELECT
        '1_Ad_Video' AS granularity,
        campaign_id,
        campaign_name,
        campaign_type,
        campaign_bid_strategy_type,
        campaign_goal_type,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__ad_video') }}
),

google_ads_youtube__adgroup__age AS (
    SELECT
        '2_Age Demographics' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_type,
        CAST(NULL AS STRING) AS campaign_bid_strategy_type,
        CAST(NULL AS STRING) AS campaign_goal_type,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__adgroup__age') }}
),

google_ads_youtube__adgroup__gender AS (
    SELECT
        '3_Gender Demographics' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_type,
        CAST(NULL AS STRING) AS campaign_bid_strategy_type,
        CAST(NULL AS STRING) AS campaign_goal_type,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__adgroup__gender') }}
),

union_ctes AS (
    SELECT * FROM google_ads_youtube__ad_video
    UNION ALL
    SELECT * FROM google_ads_youtube__adgroup__age
    UNION ALL
    SELECT * FROM google_ads_youtube__adgroup__gender
),

transformations AS (
    SELECT
        base.granularity,
        base.campaign_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "campaign_name",
            lookup_source_column = "campaign_name",
            table_alias = "friendly_names_lookup",
            target_column = "campaign_name"
        ) }}
        base.campaign_type,
        {{ platform_data_mapping.apply_data_hygiene_fields(
            lookup_dimension = "campaign_bid_strategy_type",
            lookup_source_column = "campaign_bid_strategy_type",
            table_alias = "hygiene_lookup",
            target_column = "campaign_bid_strategy_type"
        ) }}
        base.campaign_goal_type,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "google_ads_youtube"
    ) }}
    {{ platform_data_mapping.apply_data_hygiene_join(
        lookup_dimension = "campaign_bid_strategy_type",
        lookup_source_column = "campaign_bid_strategy_type",
        table_alias = "hygiene_lookup"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY granularity ASC, insertion_timestamp DESC -- Prioritise Adgroup Age Gender over Adgroup Video.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
