{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads_youtube"],
        enabled = var('include_google_ads_youtube', false)
    )
}}

WITH stg_google_ads_youtube__adgroup__gender AS (
    SELECT * FROM {{ ref('stg_google_ads_youtube__adgroup__gender') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

aggregated_google_ads_youtube__adgroup__gender AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        platform_attributes_id,
        currency,
        SUM(costs) AS costs,
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions_perc) AS video_completions_perc,
        SUM(video_views) AS video_views,
        SUM(conversions) AS conversions,
        MAX(insertion_timestamp) AS insertion_timestamp
    FROM stg_google_ads_youtube__adgroup__gender
    {{ dbt_measure_utils.group_by (n = 6) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'platform_attributes_id',
            'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_google_ads_youtube__adgroup__gender
