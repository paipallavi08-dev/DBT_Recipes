{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "double_verify"],
        enabled = var('include_double_verify', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_double_verify', 'raw_double-verify_youtube_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (
    SELECT
        -- Date
        CAST(date AS DATE) AS event_date,

        -- Platform
        CAST('youtube' AS STRING) AS platform,

        -- Platform Account 
        CAST(platform_account_id AS STRING) AS account_id,
        CAST(platform_account_name AS STRING) AS account_name,

        -- Advertiser 
        {{ dbt_measure_utils.generate_surrogate_key(['advertiser_name']) }} AS advertiser_id,
        CAST(advertiser_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(platform_campaign_id AS STRING) AS campaign_id,
        CAST(platform_campaign_name AS STRING) AS campaign_name,

        -- Media Buy
        CAST(platform_line_item_id AS STRING) AS media_buy_id,
        CAST(platform_line_item_name AS STRING) AS media_buy_name,

        -- Media
        CAST(media_type AS STRING) AS media_type,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['device_delivery_type']) }} AS device_id,
        CAST(device_delivery_type AS STRING) AS device_category,

        -- Measures
        COALESCE(CAST(audible_impressions AS INTEGER), 0) AS audible_impressions,
        COALESCE(CAST(authentic_viewable_impressions AS INTEGER), 0) AS authentic_impressions_viewable,
        COALESCE(CAST(fraud_sivt_free_ads AS INTEGER), 0) AS fraud_sivt_free_ads,
        COALESCE(CAST(audible_viewable_impressions AS INTEGER), 0) AS audible_impressions_viewable,
        COALESCE(CAST(fraud_sivt_incidents AS INTEGER), 0) AS fraud_sivt_incidents,
        COALESCE(CAST(monitored_ads AS INTEGER), 0) AS monitored_ads,
        COALESCE(CAST(authentic_ads AS INTEGER), 0) AS authentic_ads,
        COALESCE(CAST(viewable_impressions AS INTEGER), 0) AS impressions_viewable,
        COALESCE(CAST(brand_safe_ads AS INTEGER), 0) AS brand_safe_ads,
        COALESCE(CAST(viewability_measured_impressions AS INTEGER), 0) AS viewability_measured_impressions,
        COALESCE(CAST(q1_completed_and_viewable_impressions AS INTEGER), 0) AS q1_completed_and_impressions_viewable,
        COALESCE(CAST(q1_completed_impressions AS INTEGER), 0) AS q1_completed_impressions,
        COALESCE(CAST(q2_completed_and_viewable_impressions AS INTEGER), 0) AS q2_completed_and_impressions_viewable,
        COALESCE(CAST(q2_completed_impressions AS INTEGER), 0) AS q2_completed_impressions,
        COALESCE(CAST(q3_completed_and_viewable_impressions AS INTEGER), 0) AS q3_completed_and_impressions_viewable,
        COALESCE(CAST(q3_completed_impressions AS INTEGER), 0) AS q3_completed_impressions,
        COALESCE(CAST(q4_completed_and_viewable_impressions AS INTEGER), 0) AS q4_completed_and_impressions_viewable,
        COALESCE(CAST(brand_suitability_incidents AS INTEGER), 0) AS brand_suitability_incidents,
        COALESCE(CAST(brand_suitable_ads AS INTEGER), 0) AS brand_suitable_ads,

        -- Metadata
        table_suffix AS table_suffix
    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'platform',
        'account_id',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'device_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
