{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "adglow"],
        enabled = var('include_adglow', false)
    )
}}

WITH stg_adglow__metrics AS (
    SELECT * FROM {{ ref('stg_adglow__metrics') }}
),

dedup_stg_adglow__metrics AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                platform
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_adglow__metrics
    QUALIFY row_num = 1
),

aggregated_adglow_ad AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Ad Set
        media_buy_id,

        -- Ad
        creative_id,

        -- Platform
        platform,

        -- Currency & Cost Metrics
        currency,
        SUM(costs) AS costs,

        -- Delivery Metrics
        SUM(impressions) AS impressions,
        SUM(clicks) AS clicks,
        SUM(inline_link_clicks) AS inline_link_clicks,
        AVG(frequency) AS frequency,
        AVG(reach) AS reach,

        -- Engagement Metrics
        SUM(page_engagements) AS page_engagements,
        SUM(post_engagements) AS post_engagements,
        SUM(post_likes) AS post_likes,
        SUM(post_shares) AS post_shares,
        SUM(post_views) AS post_views,
        SUM(comments) AS comments,
        SUM(rsvps) AS rsvps,

        -- Video Metrics
        SUM(video_plays) AS video_plays,
        SUM(video_views) AS video_views,
        SUM(video_10_sec_views) AS video_10_sec_views,
        SUM(video_25_percent_views) AS video_25_percent_views,
        SUM(video_50_percent_views) AS video_50_percent_views,
        SUM(video_75_percent_views) AS video_75_percent_views,
        SUM(video_complete_views) AS video_complete_views,
        SUM(video_thruplay_views) AS video_thruplay_views,
        SUM(video_30_sec_views) AS video_30_sec_views,

        -- Other Metrics
        SUM(landing_page_views) AS landing_page_views,
        SUM(estimated_ad_recallers) AS estimated_ad_recallers,
        AVG(estimated_ad_recall_rate) AS estimated_ad_recall_rate,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_adglow__metrics
    {{ dbt_measure_utils.group_by(n = 7) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'platform'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_adglow_ad
