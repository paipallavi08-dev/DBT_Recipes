{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "reddit"],
        enabled = var('include_reddit', false) 
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_reddit', 'raw_google-reddit_ad-performance_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(account_id AS STRING) AS advertiser_id,
        CAST(account_name AS STRING) AS advertiser_name,
        CAST(account_click_attribution_window AS STRING) AS advertiser_click_attribution_window,
        CAST(account_view_attribution_window AS STRING) AS advertiser_view_attribution_window,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(campaign_objective AS STRING) AS campaign_category,

        -- Media Buy
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group_name AS STRING) AS media_buy_name,
        CAST(SAFE_CAST(ad_group_start_time AS TIMESTAMP) AS DATE) AS media_buy_start_date,
        CAST(SAFE_CAST(ad_group_end_time AS TIMESTAMP) AS DATE) AS media_buy_end_date,
        CAST(ad_group_bid_type AS STRING) AS media_buy_bid_strategy,
        CAST(ad_group_bid_value AS STRING) AS media_buy_bid_value,
        CAST(ad_group_goal_type AS STRING) AS media_buy_goal_type,
        CAST(ad_group_goal_value AS STRING) AS media_buy_goal_value,

        -- Creative
        CAST(ad_id AS STRING) AS creative_id,
        CAST(ad_name AS STRING) AS creative_name,
        CAST(ad_click_url AS STRING) AS creative_click_url,
        CAST(ad_post_id AS STRING) AS creative_post_id,

        -- Device & Currency
        CAST(currency AS STRING) AS currency,

        -- Cost Metric
        COALESCE(CAST(spend AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Video Metrics
        COALESCE(CAST(video_watched_25_percent AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(video_watched_50_percent AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(video_watched_75_percent AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(video_watched_100_percent AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(video_started AS INTEGER), 0) AS video_starts,
        COALESCE(CAST(video_plays_expanded AS INTEGER), 0) AS video_plays_expanded,
        COALESCE(CAST(video_viewable_impressions AS INTEGER), 0) AS video_viewable_impressions,

        -- Conversion Metrics 
        COALESCE(CAST(conversion_add_to_cart_total_value AS NUMERIC), 0) AS add_to_cart_conversions,
        COALESCE(CAST(conversion_add_to_wishlist_total_value AS NUMERIC), 0) AS add_to_wishlist_conversions,
        COALESCE(CAST(conversion_lead_total_value AS NUMERIC), 0) AS lead_conversions,
        COALESCE(CAST(conversion_purchase_total_value AS NUMERIC), 0) AS purchase_conversions,
        COALESCE(CAST(conversion_signup_total_value AS NUMERIC), 0) AS signup_conversions,
        COALESCE(CAST(conversion_custom_total_value AS NUMERIC), 0) AS custom_conversions,
        COALESCE(CAST(conversion_custom_event_1_total_value AS NUMERIC), 0) AS custom_event_1_conversions,
        COALESCE(CAST(conversion_custom_event_2_total_value AS NUMERIC), 0) AS custom_event_2_conversions,
        COALESCE(CAST(conversion_custom_event_3_total_value AS NUMERIC), 0) AS custom_event_3_conversions,
        COALESCE(CAST(conversion_custom_event_4_total_value AS NUMERIC), 0) AS custom_event_4_conversions,
        COALESCE(CAST(conversion_custom_event_5_total_value AS NUMERIC), 0) AS custom_event_5_conversions,
        COALESCE(CAST(conversion_custom_event_6_total_value AS NUMERIC), 0) AS custom_event_6_conversions,
        COALESCE(CAST(conversion_custom_event_7_total_value AS NUMERIC), 0) AS custom_event_7_conversions,
        COALESCE(CAST(conversion_custom_event_8_total_value AS NUMERIC), 0) AS custom_event_8_conversions,
        COALESCE(CAST(conversion_custom_event_9_total_value AS NUMERIC), 0) AS custom_event_9_conversions,
        COALESCE(CAST(conversion_custom_event_10_total_value AS NUMERIC), 0) AS custom_event_10_conversions,
        COALESCE(CAST(conversion_custom_event_11_total_value AS NUMERIC), 0) AS custom_event_11_conversions,
        COALESCE(CAST(conversion_custom_event_12_total_value AS NUMERIC), 0) AS custom_event_12_conversions,
        COALESCE(CAST(conversion_custom_event_13_total_value AS NUMERIC), 0) AS custom_event_13_conversions,
        COALESCE(CAST(conversion_custom_event_14_total_value AS NUMERIC), 0) AS custom_event_14_conversions,
        COALESCE(CAST(conversion_custom_event_15_total_value AS NUMERIC), 0) AS custom_event_15_conversions,
        COALESCE(CAST(conversion_custom_event_16_total_value AS NUMERIC), 0) AS custom_event_16_conversions,
        COALESCE(CAST(conversion_custom_event_17_total_value AS NUMERIC), 0) AS custom_event_17_conversions,
        COALESCE(CAST(conversion_custom_event_18_total_value AS NUMERIC), 0) AS custom_event_18_conversions,
        COALESCE(CAST(conversion_custom_event_19_total_value AS NUMERIC), 0) AS custom_event_19_conversions,
        COALESCE(CAST(conversion_custom_event_20_total_value AS NUMERIC), 0) AS custom_event_20_conversions,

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
            'currency',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
