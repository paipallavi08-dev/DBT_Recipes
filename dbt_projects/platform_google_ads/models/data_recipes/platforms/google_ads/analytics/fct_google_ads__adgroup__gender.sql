{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH stg_google_ads__ad_group__gender AS (
    SELECT * FROM {{ ref('stg_google_ads__adgroup__gender') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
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
                platform_attributes_id,
                currency
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_google_ads__ad_group__gender
    QUALIFY row_num = 1
),

aggregated_google_ads__adgroup__gender AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        platform_attributes_id,
        currency,

        -- Delivery Metrics
        SUM(impressions) AS impressions,
        SUM(clicks) AS clicks,
        SUM(video_views) AS video_views,
        SUM(interactions) AS interactions,

        -- Video Metrics
        ROUND(SUM((impressions * video_completions_25_perc))) AS video_completions_25,
        ROUND(SUM((impressions * video_completions_50_perc))) AS video_completions_50,
        ROUND(SUM((impressions * video_completions_75_perc))) AS video_completions_75,
        ROUND(SUM((impressions * video_completions_perc))) AS video_completions,

        -- Conversion/Cost Metrics
        SUM(conversions_value) AS conversions_value,
        SUM(costs) AS costs,

        MAX(insertion_timestamp) AS insertion_timestamp
    FROM dedup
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
FROM aggregated_google_ads__adgroup__gender
