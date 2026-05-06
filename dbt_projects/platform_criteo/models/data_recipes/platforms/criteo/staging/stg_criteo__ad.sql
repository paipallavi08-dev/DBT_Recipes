{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "criteo"],
        enabled = var('include_criteo', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_criteo', 'raw_criteo_ad-performance_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'day') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(day AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiserid AS STRING) AS advertiser_id,
        CAST(advertiser AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaignid AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,

        -- Media Buy
        CAST(adsetid AS STRING) AS media_buy_id,
        CAST(adset AS STRING) AS media_buy_name,
        CAST(adset_type AS STRING) AS media_buy_type,

        -- Creative
        CAST(adid AS STRING) AS creative_id,
        CAST(ad AS STRING) AS creative_name,

        -- Category
        CAST(categoryid AS STRING) AS category_id,
        CAST(category AS STRING) AS category_name,

        -- Marketing Objective
        CAST(marketingobjectiveid AS STRING) AS marketing_objective_id,
        CAST(marketingobjective AS STRING) AS marketing_objective_name,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['device']) }} AS device_id,
        CAST(device AS STRING) AS device_category,

        -- Dimensions
        CAST(currency AS STRING) AS currency,

        -- Measures
        COALESCE(CAST(advertisercost AS NUMERIC), 0) AS costs,
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(displays AS INTEGER), 0) AS impressions,
        COALESCE(CAST(appinstalls AS INTEGER), 0) AS app_installs,
        COALESCE(CAST(qualified_visits AS INTEGER), 0) AS leads,

        -- Sales and Revenue Measures
        COALESCE(CAST(revenuegeneratedpc30d AS NUMERIC), 0) AS post_click_revenue,
        COALESCE(CAST(revenuegeneratedpv24h AS NUMERIC), 0) AS post_impression_revenue,
        COALESCE(CAST(revenuegeneratedallpc30dpv24h AS NUMERIC), 0) AS revenue,
        COALESCE(CAST(salesallpv24h AS NUMERIC), 0) AS post_impression_conversions,
        COALESCE(CAST(salesallpc30d AS NUMERIC), 0) AS post_click_conversions,
        COALESCE(CAST(salespc30dpv24h AS NUMERIC), 0) AS conversions,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'device_id',
            'category_id',
            'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
