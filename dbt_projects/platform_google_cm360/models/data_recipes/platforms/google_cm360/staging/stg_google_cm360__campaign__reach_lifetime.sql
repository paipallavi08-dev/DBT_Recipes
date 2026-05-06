{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_cm360', 'raw_google-cm360_campaign-reach-and-frequency_*') }}
),

transformations AS (
    SELECT
        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,
        CAST(advertiser AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,
        CAST(campaign_start_date AS DATE) AS campaign_start_date,
        CAST(campaign_end_date AS DATE) AS campaign_end_date,

        -- Measures
        COALESCE(SAFE_CAST(unique_reach__total_reach AS INTEGER), 0) AS reach,
        COALESCE(SAFE_CAST(unique_reach__average_impression_frequency AS NUMERIC), 0) AS frequency,
        COALESCE(SAFE_CAST(impressions AS INTEGER), 0) AS impressions,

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
