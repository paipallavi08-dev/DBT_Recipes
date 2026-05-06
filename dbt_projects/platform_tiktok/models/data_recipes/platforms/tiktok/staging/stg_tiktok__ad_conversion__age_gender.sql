{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["staging", "tiktok"],
        schema = 'staging',
        enabled = var('include_tiktok', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_tiktok', 'raw_tiktok-ads_age-and-gender_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'CAST(date AS DATE)') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,
        CAST(advertiser_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,

        -- Media Buy
        CAST(adgroup_id AS STRING) AS media_buy_id,
        CAST(adgroup_name AS STRING) AS media_buy_name,

        -- Creative
        CAST(ad_id AS STRING) AS creative_id,
        CAST(ad_name AS STRING) AS creative_name,

        -- Conversions
        {{ dbt_measure_utils.generate_surrogate_key(['adgroup_optimization_event']) }} AS conversion_id,
        CAST(adgroup_optimization_event AS STRING) AS conversion_name,

        -- Platform Attributes
        {{ dbt_measure_utils.generate_surrogate_key([
            'age',
            'gender',
        ]) }} AS platform_attributes_id,
        CAST(age AS STRING) AS age,
        CAST(gender AS STRING) AS gender,

        -- Other
        SAFE_CAST(stat_time_day AS TIMESTAMP) AS stat_time_day,

        -- Currency & Cost Metric
        CAST(advertiser_currency AS STRING) AS currency,
        COALESCE(CAST(spend AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Engagement Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,

        -- Conversion Metrics
        COALESCE(CAST(conversion AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(conversion_rate AS NUMERIC), 0) AS conversion_rate,

        -- Video Metrics
        COALESCE(CAST(video_play_actions AS INTEGER), 0) AS video_views,
        COALESCE(CAST(video_views_p100 AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(video_views_p25 AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(video_views_p50 AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(video_views_p75 AS INTEGER), 0) AS video_completions_75_perc,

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
            'conversion_id',
            'platform_attributes_id',
            'currency',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
