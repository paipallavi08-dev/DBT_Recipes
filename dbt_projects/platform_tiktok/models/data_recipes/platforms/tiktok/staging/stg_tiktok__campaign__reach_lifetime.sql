{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "tiktok"],
        enabled = var('include_tiktok', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_tiktok', 'raw_tiktok-ads_campaign-reach-and-frequency_*') }}
),

transformations AS (
    SELECT

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,

        -- Measures
        COALESCE(CAST(reach AS INTEGER), 0) AS reach,
        COALESCE(CAST(frequency AS NUMERIC), 0) AS frequency,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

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
