{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "xandr"],
        enabled = var('include_xandr', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_xandr', 'raw_xandr_network-device-analytics_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'day') }}
),

transformations AS (

    SELECT

        --Date
        CAST(day AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,
        CAST(advertiser_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,

        -- Insertion Order
        CAST(insertion_order_id AS STRING) AS insertion_order_id,
        CAST(insertion_order_name AS STRING) AS insertion_order_name,

        -- Line Item
        CAST(line_item_id AS STRING) AS line_item_id,
        CAST(line_item_name AS STRING) AS line_item_name,
        CAST(bid_type AS STRING) AS line_item_bid_type,
        CAST(imp_type AS STRING) AS line_item_imp_type,
        CAST(media_type AS STRING) AS media_type,

        -- Conversions
        CAST(pixel_id AS STRING) AS conversion_id,

        -- Dimensions
        CAST(advertiser_currency AS STRING) AS currency,
        CAST(line_item_id AS STRING) AS strategy_id,
        CAST(line_item_name AS STRING) AS strategy_name,
        CAST(geo_country AS STRING) AS country_code,
        CAST(device_type AS STRING) AS device_type,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(imps AS INTEGER), 0) AS impressions,

        -- Cost Metrics
        COALESCE(CAST(cost AS NUMERIC), 0) AS costs,
        COALESCE(CAST(booked_revenue AS NUMERIC), 0) AS revenue_actual,

        -- Conversion Metrics
        COALESCE(CAST(post_click_convs AS INTEGER), 0) AS post_click_conversions,
        COALESCE(CAST(post_view_convs AS INTEGER), 0) AS post_impression_conversions,
        COALESCE(CAST(total_convs AS INTEGER), 0) AS conversions,

        -- Video Metrics
        COALESCE(CAST(completions AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(n25_pcts AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(n50_pcts AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(n75_pcts AS INTEGER), 0) AS video_completions_75_perc,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'advertiser_name',
            'campaign_id',
            'campaign_name',
            'insertion_order_id',
            'line_item_id',
            'conversion_id',
            'currency',
            'country_code',
            'device_type',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
