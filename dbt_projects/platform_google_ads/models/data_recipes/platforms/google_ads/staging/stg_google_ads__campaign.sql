{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_ads', 'raw_google-ads_campaign-performance-report_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'day') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(day AS DATE) AS event_date,

        -- Exchange
        {{ dbt_measure_utils.generate_surrogate_key(['network']) }} AS exchange_id,
        CAST(network AS STRING) AS exchange_name,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['device']) }} AS device_id,
        CAST(device AS STRING) AS device_category,

        -- Advertiser
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(customer_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,
        CAST(campaign_state AS STRING) AS campaign_status,
        CAST(start_date AS DATE) AS campaign_start_date,
        CAST(end_date AS DATE) AS campaign_end_date,
        CAST(advertising_channel AS STRING) AS campaign_type,
        CAST(budget AS NUMERIC) AS campaign_budget,

        -- Currency & Cost Metrics
        CAST(currency AS STRING) AS currency,
        COALESCE(CAST(cost AS NUMERIC), 0) AS costs,
        COALESCE(CAST(revenue_micros AS NUMERIC), 0) AS revenue,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(active_view_viewable_impressions AS INTEGER), 0) AS impressions_viewable,
        COALESCE(CAST(gmail_clicks_to_website AS INTEGER), 0) AS gmail_clicks_to_website,
        COALESCE(CAST(gmail_forwards AS INTEGER), 0) AS gmail_forwards,
        COALESCE(CAST(gmail_saves AS INTEGER), 0) AS gmail_saves,

        -- Video Metrics
        COALESCE(CAST(views AS INTEGER), 0) AS video_views,
        COALESCE(CAST(video_played_to_100_ AS NUMERIC), 0) AS video_completions_perc,

        -- Conversion Metrics
        COALESCE(CAST(interactions AS INTEGER), 0) AS interactions,
        COALESCE(CAST(conversions AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(total_conversion_value AS NUMERIC), 0) AS conversions_value,
        COALESCE(CAST(view_through_conversions AS NUMERIC), 0) AS post_impression_conversions,

        -- Search Metrics
        COALESCE(CAST(content_impression_share AS NUMERIC), 0) AS content_impression_share,
        COALESCE(CAST(content_lost_impression_share__rank_ AS NUMERIC), 0) AS content_lost_impression_share_rank,
        COALESCE(CAST(content_lost_impression_share__budget_ AS NUMERIC), 0) AS content_lost_impression_share_budget,
        COALESCE(CAST(search_impression_share AS NUMERIC), 0) AS search_impression_share,
        COALESCE(CAST(search_lost_impression_share__rank_ AS NUMERIC), 0) AS search_lost_impression_share_rank,
        COALESCE(CAST(search_lost_impression_share__budget_ AS NUMERIC), 0) AS search_lost_impression_share_budget,
        COALESCE(CAST(search_lost_top_impression_share__budget_ AS NUMERIC), 0) AS search_lost_top_impression_share_budget,
        COALESCE(CAST(search_lost_absolute_top_impression_share__budget_ AS NUMERIC), 0) AS search_lost_absolute_top_impression_share_budget, -- noqa: LT05

        -- Metadata
        table_suffix AS table_suffix

    FROM source
)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'exchange_id',
        'device_id',
        'advertiser_id',
        'campaign_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
