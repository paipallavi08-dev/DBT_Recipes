{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_ads"],
        enabled = var('include_google_ads', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_ads', 'raw_google-ads_campaign-dimensional-report_*') }}
),

transformations AS (
    SELECT

        -- Exchange
        {{ dbt_measure_utils.generate_surrogate_key(['network']) }} AS exchange_id,
        CAST(network AS STRING) AS exchange_name,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['device']) }} AS device_id,
        CAST(device AS STRING) AS device_category,

        -- Advertiser
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(COALESCE(customer_name, client_name) AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,
        CAST(campaign_state AS STRING) AS campaign_status,
        CAST(start_date AS DATE) AS campaign_start_date,
        CAST(end_date AS DATE) AS campaign_end_date,
        CAST(advertising_channel AS STRING) AS campaign_type,
        CAST(budget AS NUMERIC) AS campaign_budget,
        CAST(optimization_goal_types AS STRING) AS campaign_goal_type,
        CAST(bid_strategy_type__campaign_ AS STRING) AS campaign_bid_strategy_type,


        -- Metadata
        table_suffix AS table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'exchange_id',
        'device_id',
        'advertiser_id',
        'campaign_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
