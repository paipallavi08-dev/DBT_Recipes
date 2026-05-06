{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "tiktok"],
        schema = 'analytics',
        enabled = var('include_tiktok', false)
    )
}}

WITH staged_tiktok__ad_conversion__age_gender AS (
    SELECT * FROM {{ ref('stg_tiktok__ad_conversion__age_gender') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_staged_tiktok__ad_conversion__age_gender AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                conversion_id,
                platform_attributes_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM staged_tiktok__ad_conversion__age_gender
    QUALIFY row_num = 1
),

aggregated_tiktok__ad_conversion__age_gender AS (
    SELECT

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

        -- Conversions
        conversion_id,

        -- Platform Attributes
        platform_attributes_id,

        -- Currency & Cost Metric
        currency,
        SUM(costs) AS costs,

        -- Delivery Metrics
        SUM(impressions) AS impressions,

        -- Engagement Metrics
        SUM(clicks) AS clicks,

        -- Conversion Metrics
        SUM(conversions) AS conversions,

        -- Video Metrics
        SUM(video_views) AS video_views,
        SUM(video_completions) AS video_completions,
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_staged_tiktok__ad_conversion__age_gender
    {{ dbt_measure_utils.group_by (n = 8) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'conversion_id',
        'platform_attributes_id',
        'currency'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_tiktok__ad_conversion__age_gender
