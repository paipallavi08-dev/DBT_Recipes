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
    FROM {{ source('raw_tiktok', 'raw_tiktok-ads_ad-performance_*') }}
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

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,

        -- Media Buy
        CAST(adgroup_id AS STRING) AS media_buy_id,

        -- Creative
        CAST(ad_id AS STRING) AS creative_id,

        -- Conversions
        {{ dbt_measure_utils.generate_surrogate_key(['adgroup_optimization_event']) }} AS conversion_id,
        CAST(adgroup_optimization_event AS STRING) AS conversion_name,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(["'Mobile'"]) }} AS device_id,
        'Mobile' AS device_category,

        -- Dimensions
        CAST(advertiser_currency AS STRING) AS currency,

        -- Measures
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(sales_lead AS INTEGER), 0) AS leads,
        COALESCE(CAST(spend AS NUMERIC), 0) AS costs,
        COALESCE(CAST(cost_per_app_install AS NUMERIC), 0) AS cost_per_app_install,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(total_landing_page_view AS INTEGER), 0) AS landing_page_views,
        COALESCE(CAST(video_watched_2s AS INTEGER), 0) AS video_views_2_seconds,
        COALESCE(CAST(video_watched_6s AS INTEGER), 0) AS video_views_6_seconds,
        COALESCE(CAST(engaged_view_15s AS INTEGER), 0) AS video_views_15_seconds,
        COALESCE(CAST(video_views_p100 AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(video_views_p25 AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(video_views_p50 AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(video_views_p75 AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(video_watched_2s AS INTEGER), 0) AS video_starts,
        COALESCE(CAST(video_play_actions AS INTEGER), 0) AS video_views,
        COALESCE(CAST(likes AS INTEGER), 0) AS social_post_likes,
        COALESCE(CAST(comments AS INTEGER), 0) AS social_post_comments,
        COALESCE(CAST(follows AS INTEGER), 0) AS social_follows,
        COALESCE(CAST(shares AS INTEGER), 0) AS social_post_shares,
        COALESCE(CAST(engagements AS INTEGER), 0) AS engagements,
        COALESCE(CAST(app_install AS INTEGER), 0) AS app_installs,
        COALESCE(CAST(conversion AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(total_purchase_value AS NUMERIC), 0) AS revenue,
        COALESCE(CAST(profile_visits AS INTEGER), 0) AS visits,
        COALESCE(CAST(result AS INTEGER), 0) AS result,
        COALESCE(CAST(REPLACE(ad_creative_video_duration, '-', NULL) AS INTEGER), 0) AS video_length,
        COALESCE(CAST(form AS INTEGER), 0) AS form_submissions_website,
        COALESCE(CAST(onsite_form AS INTEGER), 0) AS form_submissions_tiktok,
        COALESCE(CAST(offline_form_events AS INTEGER), 0) AS form_submissions_offline,
        COALESCE(CAST(engaged_view AS INTEGER), 0) AS engaged_views,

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
            'device_id',
            'currency'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
