{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "twitter_ads"],
        schema = 'analytics',
        enabled = var('include_twitter_ads', false)
    )
}}

WITH staged_twitter_ads__ad AS (
    SELECT * FROM {{ ref('stg_twitter_ads__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_twitter_ads__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM staged_twitter_ads__ad
    QUALIFY row_num = 1
),

aggregated_twitter_ads__ad AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        placement,
        REGEXP_EXTRACT(media_buy_tracking_tags, r'http[s]?://[^/]+/ddm/track[^/]+/N[^/]+/B[^.]+\.(\d+)') AS cm360_placement_id,  -- noqa: LT05
        currency,

        -- Cost Metric
        costs,

        -- Delivery Metrics
        clicks,
        link_clicks,
        app_clicks,
        impressions,
        qualified_impressions,
        engagements,
        billed_engagements,
        media_engagements,
        leads,
        media_views,
        app_installs,
        social_post_shares,

        -- Social Metrics
        social_post_likes,
        social_follows,
        social_retweets,
        social_replies,

        -- Video Metrics
        video_clicks,
        video_views_3_seconds,
        video_views_6_seconds,
        video_views_15_seconds,
        video_completions_25_perc,
        video_completions_50_perc,
        video_completions_75_perc,
        video_completions,
        video_views,
        video_starts,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_twitter_ads__ad

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_twitter_ads__ad
