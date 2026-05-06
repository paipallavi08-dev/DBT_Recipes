{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "facebook_ads"],
        enabled = var('include_facebook_ads', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_facebook_ads', 'raw_facebook-ads_ad-performance_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date_start') }}
),

transformations AS (
    SELECT

        CAST(date_start AS DATE) AS event_date,

        -- Advertiser
        CAST(account_id AS STRING) AS advertiser_id,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,

        -- Media Buy
        CAST(adset_id AS STRING) AS media_buy_id,

        -- Creative
        CAST(ad_id AS STRING) AS creative_id,

        -- Conversions
        {{ dbt_measure_utils.generate_surrogate_key(['action_type']) }} AS conversion_id,
        CAST(action_type AS STRING) AS conversion_name,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['impression_device']) }} AS device_id,
        CAST(impression_device AS STRING) AS device_category,

        -- Platform Attributes
        {{ dbt_measure_utils.generate_surrogate_key([
            'publisher_platform',
            'device_platform',
            'platform_position'
        ]) }} AS platform_attributes_id,
        CAST(publisher_platform AS STRING) AS publisher_platform,
        CAST(device_platform AS STRING) AS device_platform,
        CAST(platform_position AS STRING) AS platform_position,

        -- Dimensions
        CAST(account_currency AS STRING) AS currency,
        CAST(action_attribution_window AS STRING) AS action_attribution_window,
        CAST(action_type AS STRING) AS action_type,

        -- Measures
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(clicks AS INTEGER), 0) AS social_clicks,
        COALESCE(CAST(inline_link_clicks AS INTEGER), 0) AS inline_link_clicks,
        COALESCE(CAST(outbound_clicks AS INTEGER), 0) AS outbound_clicks,
        COALESCE(CAST(spend AS NUMERIC), 0) AS costs,
        COALESCE(CAST(adset_daily_budget AS INTEGER), 0) AS media_buy_booked_cost,
        COALESCE(CAST(estimated_ad_recall_rate AS NUMERIC), 0) AS estimated_ad_recall_rate,
        COALESCE(CAST(estimated_ad_recallers AS NUMERIC), 0) AS estimated_ad_recallers,
        COALESCE(CAST(video_play_actions AS INTEGER), 0) AS video_plays,
        COALESCE(CAST(video_15_sec_watched_actions AS INTEGER), 0) AS views_15_seconds,
        COALESCE(CAST(video_30_sec_watched_actions AS INTEGER), 0) AS views_30_seconds,
        COALESCE(CAST(video_continuous_2_sec_watched_actions AS INTEGER), 0) AS video_views_2_seconds,
        COALESCE(CAST(video_p25_watched_actions AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(video_p50_watched_actions AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(video_p75_watched_actions AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(video_p100_watched_actions AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(video_avg_time_watched_actions AS NUMERIC), 0) AS video_average_duration_seconds,
        COALESCE(CAST(video_thruplay_watched_actions AS NUMERIC), 0) AS video_thruplay,
        COALESCE(CAST(canvas_avg_view_percent AS NUMERIC), 0) AS canvas_average_view_percent,
        COALESCE(CAST(canvas_avg_view_time AS NUMERIC), 0) AS canvas_average_view_time,
        COALESCE(CAST(conversions AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(actions AS INTEGER), 0) AS actions,
        COALESCE(CAST(action_values AS NUMERIC), 0) AS action_values,
        COALESCE(CAST(catalog_segment_actions AS INTEGER), 0) AS catalog_segment_actions,
        COALESCE(CAST(catalog_segment_value AS NUMERIC), 0) AS catalog_segment_value,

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
            'action_attribution_window',
            'device_id',
            'platform_attributes_id',
            'currency',
            'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
