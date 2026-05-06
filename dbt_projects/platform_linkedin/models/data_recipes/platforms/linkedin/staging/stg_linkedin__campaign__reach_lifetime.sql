{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "linkedin"],
        enabled = var('include_linkedin', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_linkedin', 'raw_linkedin-ads_campaign-reach-and-frequency_*') }}
),

transformations AS (
    SELECT

        -- Advertiser
        CAST(account_id AS STRING) AS advertiser_id,
        CAST(account_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(TIMESTAMP_MILLIS(SAFE_CAST(campaign_runschedule_start AS INT64)) AS DATE) AS campaign_start_date,
        CAST(TIMESTAMP_MILLIS(SAFE_CAST(campaign_runschedule_end AS INT64)) AS DATE) AS campaign_end_date,

        -- Measures
        COALESCE(CAST(approximatememberreach AS INTEGER), 0) AS reach,
        COALESCE(CAST(approximateuniqueimpressions AS INTEGER), 0) AS approximate_unique_impressions,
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
