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
    FROM {{ source('raw_double_verify', 'raw_double-verify_ads_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        {{ dbt_measure_utils.generate_surrogate_key(['advertiser_name']) }} AS advertiser_id,
        CAST(advertiser_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_name AS STRING) AS campaign_name,
        {{ dbt_measure_utils.generate_surrogate_key(['campaign_name']) }} AS campaign_id,

        -- Placement (Media Buy)
        CAST(placement_name AS STRING) AS media_buy_name,
        CAST(ad_server_placement_code AS STRING) AS media_buy_id,
        CAST(placement_size AS STRING) AS media_buy_size,

        -- Creative
        CAST(creative_code AS STRING) AS creative_id,

        -- Media
        CAST(media_type AS STRING) AS media_type,
        CAST(media_property AS STRING) AS media_property,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['device_delivery_type']) }} AS device_id,
        CAST(device_delivery_type AS STRING) AS device_category,

        -- Measures
        COALESCE(CAST(brand_suitability_incidents AS INTEGER), 0) AS brand_suitability_incidents,
        COALESCE(CAST(out_of_geo_incidents AS INTEGER), 0) AS out_of_geo_incidents,
        COALESCE(CAST(out_of_geo_blocks AS INTEGER), 0) AS out_of_geo_blocks,
        COALESCE(CAST(fraud_sivt_free_ads AS INTEGER), 0) AS fraud_sivt_free_ads,
        COALESCE(CAST(requests AS INTEGER), 0) AS requests,
        COALESCE(CAST(brand_suitable_ads AS INTEGER), 0) AS brand_suitable_ads,
        COALESCE(CAST(in_geo_ads AS INTEGER), 0) AS in_geo_ads,
        COALESCE(CAST(brand_suitability_blocks AS INTEGER), 0) AS brand_suitability_blocked_ads,
        COALESCE(CAST(fraud_sivt_incidents AS INTEGER), 0) AS fraud_sivt_incidents,
        COALESCE(CAST(blocks AS INTEGER), 0) AS blocks,
        COALESCE(CAST(monitored_ads AS INTEGER), 0) AS monitored_ads,
        COALESCE(CAST(authentic_ads AS INTEGER), 0) AS authentic_ads,
        COALESCE(CAST(measured_impressions AS INTEGER), 0) AS measured_impressions,
        COALESCE(CAST(fraud_sivt_blocks AS INTEGER), 0) AS fraud_sivt_blocks,
        COALESCE(CAST(unique_incidents AS INTEGER), 0) AS unique_incidents,
        COALESCE(CAST(viewable_impressions AS INTEGER), 0) AS impressions_viewable,
        COALESCE(CAST(completed_impressions AS INTEGER), 0) AS impressions_completed,
        COALESCE(CAST(q1_completed_impressions AS INTEGER), 0) AS q1_completed_impressions,
        COALESCE(CAST(q2_completed_impressions AS INTEGER), 0) AS q2_completed_impressions,
        COALESCE(CAST(q1_viewable_impressions AS INTEGER), 0) AS q1_impressions_viewable,
        COALESCE(CAST(q2_viewable_impressions AS INTEGER), 0) AS q2_impressions_viewable,
        COALESCE(CAST(q3_completed_impressions AS INTEGER), 0) AS q3_completed_impressions,
        COALESCE(CAST(q4_viewable_impressions AS INTEGER), 0) AS q4_impressions_viewable,
        COALESCE(CAST(q3_viewable_impressions AS INTEGER), 0) AS q3_impressions_viewable,
        COALESCE(CAST(total_time__hr____authentic_viewable_impressions AS NUMERIC), 0)
            AS total_time_hr_authentic_impressions_viewable,
        COALESCE(CAST(total_time__hr____viewable_impressions AS NUMERIC), 0) AS total_time_hr_impressions_viewable,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'campaign_id',
        'advertiser_id',
        'media_buy_id',
        'creative_id',
        'device_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
