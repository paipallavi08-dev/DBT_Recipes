{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "adjust"],
        enabled = var('include_adjust', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_adjust', 'raw_adjust-report-service_adjust-performance-overview_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'CAST(day AS DATE)') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(day AS DATE) AS event_date,

        -- Advertiser

        -- Campaign
        {{ dbt_measure_utils.generate_surrogate_key(['campaign']) }} AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,
        CAST(campaign_id_network AS STRING) AS campaign_id_network,
        CAST(campaign_network AS STRING) AS campaign_name_network,

        -- Media Buy
        {{ dbt_measure_utils.generate_surrogate_key(['adgroup']) }} AS media_buy_id,
        CAST(adgroup AS STRING) AS media_buy_name,

        -- Creative
        {{ dbt_measure_utils.generate_surrogate_key(['creative']) }} AS creative_id,
        CAST(creative AS STRING) AS creative_name,

        -- Country
        CAST(country AS STRING) AS country,

        -- Dimensions
        CAST(network AS STRING) AS network,
        CAST(os_name AS STRING) AS os_name,
        CAST(region AS STRING) AS region,
        CAST(tracker_token AS STRING) AS tracker_token,
        CAST(app_token AS STRING) AS app_token,
        CAST(app AS STRING) AS app,

        -- Currency & Cost Metrics
        CAST(currency AS STRING) AS currency,
        COALESCE(CAST(cost AS NUMERIC), 0) AS costs,
        COALESCE(CAST(revenue AS NUMERIC), 0) AS revenue,
        COALESCE(CAST(all_revenue AS NUMERIC), 0) AS all_revenue,
        COALESCE(CAST(cohort_revenue AS NUMERIC), 0) AS cohort_revenue,
        COALESCE(CAST(revenue_events AS NUMERIC), 0) AS revenue_events,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(installs AS NUMERIC), 0) AS app_installs,
        COALESCE(CAST(sessions AS NUMERIC), 0) AS app_sessions,
        COALESCE(CAST(uninstalls AS NUMERIC), 0) AS app_uninstalls,
        COALESCE(CAST(reinstalls AS NUMERIC), 0) AS app_reinstalls,
        COALESCE(CAST(first_uninstalls AS NUMERIC), 0) AS app_first_uninstalls,
        COALESCE(CAST(first_reinstalls AS NUMERIC), 0) AS app_first_reinstalls,
        COALESCE(CAST(reattributions AS NUMERIC), 0) AS reattributions,
        COALESCE(CAST(limit_ad_tracking_installs AS NUMERIC), 0) AS limit_ad_tracking_installs,
        COALESCE(CAST(limit_ad_tracking_reattributions AS NUMERIC), 0) AS limit_ad_tracking_reattributions,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'country',
            'network',
            'os_name',
            'region',
            'tracker_token',
            'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
