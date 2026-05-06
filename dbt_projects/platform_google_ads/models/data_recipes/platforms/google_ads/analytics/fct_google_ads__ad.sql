{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH dwh_google_ads__ad AS (
    SELECT * FROM {{ ref('dwh_google_ads__ad') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_dwh_google_ads__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                exchange_id,
                device_id,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM dwh_google_ads__ad
    QUALIFY row_num = 1
),

aggregated_google_ads__ad AS (
    SELECT

        -- Date
        event_date,

        -- Exchange
        exchange_id,

        -- Device
        device_id,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Creative
        creative_id,

        -- Currency & Cost Metrics
        currency,
        SUM(costs) AS costs,
        SUM(revenue) AS revenue,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(gmail_clicks_to_website) AS gmail_clicks_to_website,
        SUM(gmail_forwards) AS gmail_forwards,
        SUM(gmail_saves) AS gmail_saves,

        --  Conversion Metrics
        SUM(interactions) AS interactions,
        SUM(conversions) AS conversions,
        SUM(conversions_value) AS conversions_value,
        SUM(post_impression_conversions) AS post_impression_conversions,

        --  Video Metrics
        SUM(video_views) AS video_views,
        SUM(video_completions) AS video_completions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_dwh_google_ads__ad
    {{ dbt_measure_utils.group_by (n = 8) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'exchange_id',
        'device_id',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_google_ads__ad
