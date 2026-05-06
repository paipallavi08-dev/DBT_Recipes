{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_dv360"],
        enabled = var('include_google_dv360', false)
    )
}}

WITH stg_google_dv360__adgroup__audience AS (
    SELECT * FROM {{ ref('stg_google_dv360__adgroup__audience') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google_dv360__adgroup__audience AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                audience_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_dv360__adgroup__audience
    QUALIFY row_num = 1
),

aggregated_google_dv360__adgroup__audience AS (
    SELECT

        event_date,

        -- Dimensions Reference
        advertiser_id,
        campaign_id,
        media_buy_id,
        audience_id,
        currency,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,

        -- Cost Metrics
        SUM(costs) AS costs,
        SUM(media_cost) AS media_cost,
        SUM(cm360_post_click_revenue + cm360_post_view_revenue) AS revenue,

        -- Video Metrics
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_starts) AS video_starts,

        -- Conversion Metrics
        SUM(conversions) AS conversions,
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google_dv360__adgroup__audience
    {{ dbt_measure_utils.group_by (n = 6) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'audience_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_google_dv360__adgroup__audience
