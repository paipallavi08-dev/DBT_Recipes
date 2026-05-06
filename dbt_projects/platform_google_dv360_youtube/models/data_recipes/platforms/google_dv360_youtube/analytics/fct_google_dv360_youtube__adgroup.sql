{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "google_dv360_youtube"],
        schema = 'analytics',
        enabled = var('include_google_dv360_youtube', false)
    )
}}

WITH dwh_google_dv360__adgroup AS (
    SELECT * FROM {{ ref('dwh_google_dv360__adgroup') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

aggregated_google_dv360__adgroup AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        video_id,
        currency,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,

        -- Cost Metrics
        SUM(costs) AS costs,
        SUM(media_cost) AS media_cost,
        SUM(cpm_fee_1) AS cpm_fee_1,
        SUM(cpm_fee_2) AS cpm_fee_2,
        SUM(cpm_fee_3) AS cpm_fee_3,
        SUM(cpm_fee_4) AS cpm_fee_4,
        SUM(cpm_fee_5) AS cpm_fee_5,
        SUM(data_fees) AS data_fees,
        SUM(media_fee_1) AS media_fee_1,
        SUM(media_fee_2) AS media_fee_2,
        SUM(media_fee_3) AS media_fee_3,
        SUM(media_fee_4) AS media_fee_4,
        SUM(media_fee_5) AS media_fee_5,

        -- Video Metrics
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_views) AS video_views,
        SUM(impressions) AS video_starts,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(impressions_measurable) AS impressions_measurable,

        -- Conversion Metrics
        SUM(conversions) AS conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(store_visit_conversions) AS store_visit_conversions,
        SUM(total_conversion_value) AS total_conversion_value,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dwh_google_dv360__adgroup
    {{ dbt_measure_utils.group_by (n = 6) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'video_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_google_dv360__adgroup
