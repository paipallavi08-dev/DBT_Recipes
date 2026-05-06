{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "google_ads_youtube"],
        schema = 'analytics',
        enabled = var('include_google_ads_youtube', false)
    )
}}

WITH google_ads_youtube__ad_video AS (
    SELECT * FROM {{ ref('stg_google_ads_youtube__ad_video') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_google_ads_youtube__ad_video AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                campaign_id,
                media_buy_id,
                creative_id,
                video_id,
                device_id,
                exchange_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM google_ads_youtube__ad_video
    QUALIFY row_num = 1
),

aggregated_google_ads_youtube__ad_video AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Creative
        creative_id,

        -- Video
        video_id,

        -- Exchange
        exchange_id,

        -- Dimensions
        device_id,

        -- Currency & Cost Metrics
        currency,
        SUM(costs) AS costs,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(engagements) AS engagements,

        -- Video Metrics
        AVG(video_duration) AS average_video_duration,
        ROUND(SUM((impressions * video_completions_25_perc))) AS video_completions_25,
        ROUND(SUM((impressions * video_completions_50_perc))) AS video_completions_50,
        ROUND(SUM((impressions * video_completions_75_perc))) AS video_completions_75,
        ROUND(SUM((impressions * video_completions_perc))) AS video_completions,
        SUM(video_views) AS video_views,
        SUM(impressions) AS video_starts,

        -- Conversion Metrics
        SUM(conversions) AS conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_google_ads_youtube__ad_video
    {{ dbt_measure_utils.group_by (n = 9) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'video_id',
        'device_id',
        'exchange_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_google_ads_youtube__ad_video
