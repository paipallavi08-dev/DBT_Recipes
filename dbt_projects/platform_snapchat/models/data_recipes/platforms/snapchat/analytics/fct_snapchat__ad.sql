{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "snapchat"],
        enabled = var('include_snapchat', false)
    )
}}

WITH stg_snapchat__ad AS (
    SELECT * FROM {{ ref('stg_snapchat__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_snapchat__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_snapchat__ad
    QUALIFY row_num = 1
),

aggregated_snapchat__ad AS (

    SELECT

        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Creative
        creative_id,
        currency,

        -- Measures
        SUM(clicks) AS clicks,
        SUM(leads) AS leads,
        SUM(display_time) AS display_time,
        AVG(frequency) AS frequency,
        SUM(impressions) AS impressions,
        SUM(earned_impressions) AS earned_impressions,
        SUM(impressions_measurable) AS impressions_measurable,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(costs) AS costs,
        SUM(shares) AS shares,
        SUM(app_installs) AS app_installs,
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_views) AS video_views,
        SUM(video_views_15_seconds) AS video_views_15_seconds,
        SUM(landing_page_views) AS landing_page_views,
        SUM(visits) AS visits,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_snapchat__ad
    {{ dbt_measure_utils.group_by (n = 6) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'currency'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_snapchat__ad
