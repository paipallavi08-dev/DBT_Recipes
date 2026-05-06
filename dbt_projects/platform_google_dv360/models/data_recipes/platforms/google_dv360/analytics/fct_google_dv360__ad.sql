{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_dv360"],
        enabled = var('include_google_dv360', false)
    )
}}

WITH stg_google_dv360__ad_conversion AS (
    SELECT * FROM {{ ref('stg_google_dv360__ad_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google_dv360__ad_conversion AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                creative_height,
                creative_width,
                conversion_id,
                exchange_id,
                country,
                device_id,
                cm360_placement_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_dv360__ad_conversion
    QUALIFY row_num = 1
),

aggregated_google_dv360__ad_conversion AS (
    SELECT

        event_date,

        -- Dimensions Reference
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        exchange_id,
        cm360_placement_id,

        -- Dimensions
        country,
        device_id,

        -- Currency & Cost Metrics
        currency,
        SUM(costs) AS costs,
        SUM(media_cost) AS media_cost,
        SUM(total_media_cost_usd) AS total_media_cost_usd,
        SUM(cm360_post_click_revenue + cm360_post_view_revenue) AS revenue,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(engagements) AS engagements,
        SUM(cpm) AS cpm,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(impressions_measurable) AS impressions_measurable,
        SUM(impressions_audible_visible_completion) AS impressions_audible_visible_completion,

        -- Video Metrics
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_starts) AS video_starts,
        SUM(video_skips) AS video_skips,

        -- Audio Metrics
        SUM(audio_completions) AS audio_completions,

        -- Conversion Metrics
        SUM(conversions) AS conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google_dv360__ad_conversion
    {{ dbt_measure_utils.group_by (n = 10) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'exchange_id',
        'country',
        'device_id',
        'cm360_placement_id',
        'currency'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_google_dv360__ad_conversion
