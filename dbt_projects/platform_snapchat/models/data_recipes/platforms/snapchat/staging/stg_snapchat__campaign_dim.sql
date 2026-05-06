{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "snapchat"],
        enabled = var('include_snapchat', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_snapchat', 'raw_snapchat_metadata-campaign_*') }}
    WHERE 1 = 1
),

transformations AS (

    SELECT

        --Advertiser
        CAST(ad_account_id AS STRING) AS advertiser_id,

        -- Campaign
        CAST(id AS STRING) AS campaign_id,
        CAST(name AS STRING) AS campaign_name,
        CAST(objective AS STRING) AS campaign_category,
        CAST(status AS STRING) AS campaign_status,
        CAST(CAST(start_time AS TIMESTAMP) AS DATE) AS campaign_start_date,
        CAST(CAST(end_time AS TIMESTAMP) AS DATE) AS campaign_end_date,
        CAST(lifetime_spend_cap_micro AS NUMERIC) AS campaign_budget,

        CAST(buy_model AS STRING) AS buy_model,
        CAST(delivery_status AS STRING) AS delivery_status,
        CAST(creation_state AS STRING) AS creation_state,
        CAST(pacing_properties_version AS STRING) AS pacing_properties_version,
        CAST(daily_budget_micro AS STRING) AS daily_budget_micro,
        CAST(objective_v2_properties AS STRING) AS objective_v2_properties,
        CAST(pacing_level AS STRING) AS pacing_level,
        CAST(regulations AS STRING) AS regulations,

        SAFE_CAST(updated_at AS TIMESTAMP) AS updated_at,
        SAFE_CAST(created_at AS TIMESTAMP) AS created_at,

        table_suffix AS table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'advertiser_id',
        'campaign_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
