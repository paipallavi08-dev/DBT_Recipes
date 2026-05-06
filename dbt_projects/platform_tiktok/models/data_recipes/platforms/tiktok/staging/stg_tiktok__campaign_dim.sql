{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "tiktok"],
        enabled = var('include_tiktok', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_tiktok', 'raw_tiktok-ads_metadata-campaign_*') }}
    WHERE
        1 = 1
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(campaign_type AS STRING) AS campaign_type,
        CAST(objective_type AS STRING) AS campaign_category,
        CAST(objective AS STRING) AS campaign_objective,
        CAST(budget AS NUMERIC) AS campaign_budget,
        CAST(budget_mode AS STRING) AS campaign_budget_mode,

        CAST(create_time AS TIMESTAMP) AS create_time,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
