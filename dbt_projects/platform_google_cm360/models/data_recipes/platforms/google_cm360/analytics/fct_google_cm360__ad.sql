{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH stg_google_cm360__ad AS (
    SELECT * FROM {{ ref('stg_google_cm360__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google_cm360__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                ad_id,
                site_id,
                creative_id,
                creative_size,
                conversion_id,
                device_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_cm360__ad
    QUALIFY row_num = 1
),

aggregated_google_cm360__ad AS (
    SELECT

        event_date,

        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,

        -- Device
        device_id,

        -- Currency & Cost Metrics
        currency,
        site_id,
        SUM(costs) AS costs,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(impressions_measurable) AS impressions_measurable,
        SUM(impressions_analyzed) AS impressions_analyzed,

        -- Video Metrics
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_plays) AS video_plays,
        SUM(video_views) AS video_views,

        -- Conversion Metrics
        SUM(conversions) AS conversions,
        SUM(revenue) AS revenue,
        SUM(interactions) AS interactions,

        -- Booked Metrics
        SUM(impressions_booked) AS impressions_booked,
        SUM(clicks_booked) AS clicks_booked,
        SUM(costs_booked) AS costs_booked,
        SUM(impressions_viewable_booked) AS impressions_viewable_booked,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google_cm360__ad
    {{ dbt_measure_utils.group_by (n = 8) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'device_id',
        'site_id'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_google_cm360__ad
