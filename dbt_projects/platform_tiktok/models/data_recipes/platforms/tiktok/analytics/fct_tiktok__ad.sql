{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "tiktok"],
        schema = 'analytics',
        enabled = var('include_tiktok', false)
    )
}}

WITH warehouse_tiktok__ads AS (
    SELECT * FROM {{ ref('dwh_tiktok__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_dwh_tiktok__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                device_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM warehouse_tiktok__ads
    QUALIFY row_num = 1
),

aggregated_tiktok__ad AS (
    SELECT
        event_date,
        device_id,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        currency,

        -- Metrics
        SUM(clicks) AS clicks,
        SUM(leads) AS leads,
        SUM(form_submissions_website) AS form_submissions_website,
        SUM(form_submissions_tiktok) AS form_submissions_tiktok,
        SUM(form_submissions_offline) AS form_submissions_offline,
        SUM(costs) AS costs,
        SUM(cost_per_app_install) AS cost_per_app_install,
        SUM(impressions) AS impressions,
        SUM(landing_page_views) AS landing_page_views,
        SUM(visits) AS visits,
        SUM(result) AS result,
        SUM(video_views_2_seconds) AS video_views_2_seconds,
        SUM(video_views_6_seconds) AS video_views_6_seconds,
        SUM(video_views_15_seconds) AS video_views_15_seconds,
        SUM(video_completions) AS video_completions,
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_starts) AS video_starts,
        SUM(video_views) AS video_views,
        SUM(video_views) AS video_length,
        SUM(social_post_likes) AS social_post_likes,
        SUM(social_post_comments) AS social_post_comments,
        SUM(social_follows) AS social_follows,
        SUM(social_post_shares) AS social_post_shares,
        SUM(engagements) AS engagements,
        SUM(app_installs) AS app_installs,
        SUM(conversions) AS conversions,
        SUM(revenue) AS revenue,
        SUM(engaged_views) AS engaged_views,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_dwh_tiktok__ad
    {{ dbt_measure_utils.group_by (n = 7) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'device_id',
        'currency'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_tiktok__ad
