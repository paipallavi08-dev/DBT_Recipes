{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "criteo"],
        enabled = var('include_criteo', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_criteo', 'raw_criteo_campaign-reach-and-frequency_*') }}
),

transformations AS (
    SELECT
        -- Advertiser
        CAST(advertiserid AS STRING) AS advertiser_id,
        CAST(advertiser AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaignid AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,

        -- Measures
        COALESCE(CAST(reach AS INTEGER), 0) AS reach,
        COALESCE(CAST(displays AS INTEGER), 0) AS impressions,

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
