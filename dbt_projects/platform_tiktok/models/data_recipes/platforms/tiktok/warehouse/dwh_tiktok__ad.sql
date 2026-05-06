{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'warehouse',
        tags = ["warehouse", "tiktok"],
        enabled = var('include_tiktok', false)
    )
}}

WITH staged_tiktok_ads AS (
    SELECT

        'Standard' AS ad_type,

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

        -- Dimensions
        currency,
        device_id,
        device_category,

        -- Measures
        SUM(clicks) AS clicks,
        SUM(leads) AS leads,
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
        SUM(video_length) AS video_length,
        SUM(social_post_likes) AS social_post_likes,
        SUM(social_post_comments) AS social_post_comments,
        SUM(social_follows) AS social_follows,
        SUM(social_post_shares) AS social_post_shares,
        SUM(engagements) AS engagements,
        SUM(app_installs) AS app_installs,
        SUM(conversions) AS conversions,
        SUM(revenue) AS revenue,
        SUM(form_submissions_website) AS form_submissions_website,
        SUM(form_submissions_tiktok) AS form_submissions_tiktok,
        SUM(form_submissions_offline) AS form_submissions_offline,
        SUM(engaged_views) AS engaged_views
    FROM {{ ref("stg_tiktok__ad_conversion") }}
    {{ dbt_measure_utils.group_by (n = 9) }}
),

staged_tiktok_reservation_ads AS (
    SELECT

        'Reservation' AS ad_type,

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

        -- Dimensions
        currency,
        device_id,
        device_category,

        -- Measures
        clicks,
        CAST(NULL AS NUMERIC) AS leads,
        CAST(NULL AS NUMERIC) AS costs,
        CAST(NULL AS NUMERIC) AS cost_per_app_install,
        impressions,
        CAST(NULL AS NUMERIC) AS landing_page_views,
        visits,
        CAST(NULL AS INTEGER) AS result,
        video_views_2_seconds,
        CAST(NULL AS INTEGER) AS video_views_6_seconds,
        CAST(NULL AS NUMERIC) AS video_views_15_seconds,
        video_completions,
        video_completions_25_perc,
        video_completions_50_perc,
        video_completions_75_perc,
        video_starts,
        video_views,
        video_length,
        social_post_likes,
        social_post_comments,
        social_follows,
        social_post_shares,
        engagements,
        CAST(NULL AS INTEGER) AS app_installs,
        CAST(NULL AS NUMERIC) AS conversions,
        CAST(NULL AS NUMERIC) AS revenue,
        CAST(NULL AS INTEGER) AS form_submissions_website,
        CAST(NULL AS INTEGER) AS form_submissions_tiktok,
        CAST(NULL AS INTEGER) AS form_submissions_offline,
        CAST(NULL AS INTEGER) AS engaged_views
    FROM {{ ref("stg_tiktok__ad__reservation") }}
),

ads_unioned AS (
    SELECT * FROM staged_tiktok_ads

    UNION ALL

    SELECT * FROM staged_tiktok_reservation_ads
),

dedup AS (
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
            ORDER BY event_date DESC, ad_type DESC -- prioritise data from standard ad table.
        ) AS row_num
    FROM ads_unioned
    QUALIFY row_num = 1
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
    * EXCEPT (row_num, ad_type),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
