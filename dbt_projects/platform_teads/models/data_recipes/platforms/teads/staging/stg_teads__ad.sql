{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "teads"],
        enabled = var('include_teads', false) 
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_teads', 'raw_teads-ads_standard-report_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'day') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(day AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,
        CAST(advertiser_name AS STRING) AS advertiser_name,

        -- Seat
        CAST(seat_id AS STRING) AS seat_id,
        CAST(seat_name AS STRING) AS seat_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(campaign_currency AS STRING) AS campaign_currency,

        -- Media Buy
        CAST(line_item_id AS STRING) AS media_buy_id,
        CAST(line_item_name AS STRING) AS media_buy_name,

        -- Creative
        CAST(creative_id AS STRING) AS creative_id,
        CAST(creative_name AS STRING) AS creative_name,

        -- Currency & Cost Metric
        CAST(budget_spent_currency AS STRING) AS currency,
        COALESCE(CAST(budget_spent AS NUMERIC), 0) AS budget_spent,
        COALESCE(CAST(budget_delivered AS NUMERIC), 0) AS budget_delivered,
        COALESCE(CAST(budget_delivered_total_ad_cost AS NUMERIC), 0) AS budget_delivered_advertising_value,
        COALESCE(CAST(fee AS NUMERIC), 0) AS budget_spent_ad_manager_fee,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(moat___valid_and_viewable_impressions AS INTEGER), 0) AS impressions_viewable,

        -- Video Metrics
        COALESCE(CAST(video_completes AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(video_starts AS INTEGER), 0) AS video_starts,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'seat_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'currency',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
