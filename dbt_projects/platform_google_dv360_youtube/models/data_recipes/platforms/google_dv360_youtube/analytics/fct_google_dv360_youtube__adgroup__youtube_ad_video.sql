{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "google_dv360_youtube"],
        schema = 'analytics',
        enabled = var('include_google_dv360_youtube', false)
    )
}}

WITH stg_google_dv360_youtube__adgroup__youtube_ad_video AS (
    SELECT * FROM {{ ref('stg_google_dv360_youtube__adgroup__youtube_ad_video') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google_dv360_youtube__adgroup__youtube_ad_video AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                video_id,
                video_duration
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_dv360_youtube__adgroup__youtube_ad_video
    QUALIFY row_num = 1
),

aggregated_google_dv360_youtube__video_duration AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        video_id,
        video_duration,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google_dv360_youtube__adgroup__youtube_ad_video
    {{ dbt_measure_utils.group_by (n = 6) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'video_id',
        'video_duration'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_google_dv360_youtube__video_duration
