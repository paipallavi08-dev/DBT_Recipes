{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_ads_youtube"],
        enabled = var('include_google_ads_youtube', false)
    )
}}


WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_ads_youtube', 'raw_google-ads_youtube-search-performance_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'day') }}

),

transformations AS (
    SELECT

        CAST(day AS DATE) AS event_date,

        -- Advertiser
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(customer_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,
        CAST(advertising_channel AS STRING) AS campaign_type,
        CAST(bid_strategy_type__campaign_ AS STRING) AS campaign_bid_strategy_type,
        CAST(optimization_goal_types AS STRING) AS campaign_goal_type,

        -- Media Buy
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group AS STRING) AS media_buy_name,
        CAST(ad_group_type AS STRING) AS media_buy_type,

        -- Creative
        CAST(ad_id AS STRING) AS creative_id,
        CAST(ad_name AS STRING) AS creative_name,
        CAST(ad_type AS STRING) AS creative_type,
        CAST(headline_1 AS STRING) AS creative_headline,
        CAST(image_height AS STRING) AS creative_height,
        CAST(image_width AS STRING) AS creative_width,
        CAST(ad_group_ad_labels AS STRING) AS creative_label,

        -- Video
        CAST(video_id AS STRING) AS video_id,
        CAST(video_title AS STRING) AS video_title,
        CAST(video_channel_id AS STRING) AS video_channel_id,

        -- Exchange
        {{ dbt_measure_utils.generate_surrogate_key(['network']) }} AS exchange_id,
        CAST(network AS STRING) AS exchange_name,

        -- Dimensions
        {{ dbt_measure_utils.generate_surrogate_key(['device']) }} AS device_id,
        CAST(device AS STRING) AS device_category,
        CAST(currency AS STRING) AS currency,

        -- Cost Metrics
        CAST(cost AS NUMERIC) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(engagements AS INTEGER), 0) AS engagements,

        -- Video Metrics
        COALESCE(CAST(video_duration AS INTEGER), 0) AS video_duration,
        COALESCE(CAST(video_played_to_25_ AS NUMERIC), 0) AS video_completions_25_perc,
        COALESCE(CAST(video_played_to_50_ AS NUMERIC), 0) AS video_completions_50_perc,
        COALESCE(CAST(video_played_to_75_ AS NUMERIC), 0) AS video_completions_75_perc,
        COALESCE(CAST(video_played_to_100_ AS NUMERIC), 0) AS video_completions_perc,
        COALESCE(CAST(views AS INTEGER), 0) AS video_views,

        -- Conversion Metrics
        COALESCE(CAST(conversions AS NUMERIC), 0) AS conversions,

        table_suffix AS table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'video_id',
        'device_id',
        'exchange_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
