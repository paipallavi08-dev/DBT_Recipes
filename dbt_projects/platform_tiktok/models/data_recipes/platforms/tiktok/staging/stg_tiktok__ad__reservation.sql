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
    FROM {{ source('raw_tiktok', 'raw_tiktok-ads_reservation-ad-performance_*') }}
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

        -- Dimensions
        CAST(advertiser_currency AS STRING) AS currency,
        {{ dbt_measure_utils.generate_surrogate_key(["'Mobile'"]) }} AS device_id,
        'Mobile' AS device_category,

        -- Measures
        COALESCE(CAST(REPLACE(clicks, '-', NULL) AS INTEGER), 0) AS clicks,
        COALESCE(CAST(REPLACE(impressions, '-', NULL) AS INTEGER), 0) AS impressions,
        COALESCE(CAST(REPLACE(video_watched_2s, '-', NULL) AS INTEGER), 0) AS video_views_2_seconds,
        COALESCE(CAST(REPLACE(video_views_p100, '-', NULL) AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(REPLACE(video_views_p25, '-', NULL) AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(REPLACE(video_views_p50, '-', NULL) AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(REPLACE(video_views_p75, '-', NULL) AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(REPLACE(video_watched_2s, '-', NULL) AS INTEGER), 0) AS video_starts,
        COALESCE(CAST(REPLACE(video_play_actions, '-', NULL) AS INTEGER), 0) AS video_views,
        COALESCE(CAST(REPLACE(likes, '-', NULL) AS INTEGER), 0) AS social_post_likes,
        COALESCE(CAST(REPLACE(comments, '-', NULL) AS INTEGER), 0) AS social_post_comments,
        COALESCE(CAST(REPLACE(follows, '-', NULL) AS INTEGER), 0) AS social_follows,
        COALESCE(CAST(REPLACE(shares, '-', NULL) AS INTEGER), 0) AS social_post_shares,
        COALESCE(CAST(REPLACE(engagements, '-', NULL) AS INTEGER), 0) AS engagements,
        COALESCE(CAST(REPLACE(profile_visits, '-', NULL) AS INTEGER), 0) AS visits,
        COALESCE(CAST(REPLACE(ad_creative_video_duration, '-', NULL) AS INTEGER), 0) AS video_length,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'creative_id'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
