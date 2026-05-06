{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "sklik"],
        enabled = var('include_sklik', false) 
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_sklik', 'raw_sklik_adgroup-report_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(account_id AS STRING) AS advertiser_id,
        CAST(account_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,

        -- Media Buy
        CAST(id AS STRING) AS media_buy_id,
        CAST(name AS STRING) AS media_buy_name,

        -- Breakdowns
        CAST(granularity AS STRING) AS granularity,

        -- Currency & Cost Metric
        CAST("CZK" AS STRING) AS currency,
        (COALESCE(CAST(totalmoney AS NUMERIC), 0) / 100) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Conversion Metrics 
        COALESCE(CAST(conversions AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(conversionvalue AS NUMERIC), 0) AS conversions_value,

        -- Search Metrics
        COALESCE(CAST(avgpos AS NUMERIC), 0) AS position,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'currency',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
