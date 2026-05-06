{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "adglow"],
        enabled = var('include_adglow', false)
    )
}}

WITH

source AS (

    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_adglow', 'raw_adglow_metrics_*') }}

),

transformations AS (
    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Account
        CAST(account_id AS STRING) AS advertiser_id,
        CAST(account_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,

        -- Ad Set
        CAST(adset_id AS STRING) AS media_buy_id,
        CAST(adset_name AS STRING) AS media_buy_name,

        -- Ad
        CAST(ad_id AS STRING) AS creative_id,
        CAST(ad_name AS STRING) AS creative_name,
        CAST(ad_title AS STRING) AS creative_title,
        CAST(ad_url AS STRING) AS creative_display_url,

        -- Platform
        CAST(platform AS STRING) AS platform,

        -- Currency & Cost Metrics
        'EUR' AS currency,
        COALESCE(CAST(spent AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(inline_link_clicks AS INTEGER), 0) AS inline_link_clicks,
        COALESCE(CAST(frequency AS NUMERIC), 0) AS frequency,
        COALESCE(CAST(reach AS INTEGER), 0) AS reach,

        -- Engagement Metrics
        COALESCE(CAST(page_engagement AS INTEGER), 0) AS page_engagements,
        COALESCE(CAST(post_engagement AS INTEGER), 0) AS post_engagements,
        COALESCE(CAST(post_like AS INTEGER), 0) AS post_likes,
        COALESCE(CAST(post_share AS INTEGER), 0) AS post_shares,
        COALESCE(CAST(photo_view AS INTEGER), 0) AS post_views,
        COALESCE(CAST(comment AS INTEGER), 0) AS comments,
        COALESCE(CAST(rsvp AS INTEGER), 0) AS rsvps,

        -- Video Metrics
        COALESCE(CAST(video_play AS INTEGER), 0) AS video_plays,
        COALESCE(CAST(video_view AS INTEGER), 0) AS video_views,
        COALESCE(CAST(video_10_sec AS INTEGER), 0) AS video_10_sec_views,
        COALESCE(CAST(video_25_percent AS INTEGER), 0) AS video_25_percent_views,
        COALESCE(CAST(video_50_percent AS INTEGER), 0) AS video_50_percent_views,
        COALESCE(CAST(video_75_percent AS INTEGER), 0) AS video_75_percent_views,
        COALESCE(CAST(video_100_percent AS INTEGER), 0) AS video_complete_views,
        COALESCE(CAST(video_thruplay AS INTEGER), 0) AS video_thruplay_views,
        COALESCE(CAST(video_30_sec AS INTEGER), 0) AS video_30_sec_views,

        -- Other Metrics
        COALESCE(CAST(landing_page_views AS INTEGER), 0) AS landing_page_views,
        COALESCE(CAST(estimated_ad_recallers AS INTEGER), 0) AS estimated_ad_recallers,
        COALESCE(CAST(estimated_ad_recall_rate AS NUMERIC), 0) AS estimated_ad_recall_rate,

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
        'platform',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
