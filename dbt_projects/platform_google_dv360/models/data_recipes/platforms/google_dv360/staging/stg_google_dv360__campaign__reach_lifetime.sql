{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_dv360"],
        enabled = var('include_google_dv360', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_dv360', 'raw_google-dv360_campaign-reach-and-frequency_*') }}
),

transformations AS (
    SELECT

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,
        CAST(partner_id AS STRING) AS partner_id,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,
        COALESCE(
            SAFE.PARSE_DATE('%Y-%m-%d', start_date),
            SAFE.PARSE_DATE('%m/%d/%Y', SPLIT(start_date, ' ')[OFFSET(0)])
        ) AS start_date,
        COALESCE(
            SAFE.PARSE_DATE('%Y-%m-%d', end_date),
            SAFE.PARSE_DATE('%m/%d/%Y', SPLIT(end_date, ' ')[OFFSET(0)])
        ) AS end_date,
        COALESCE(
            SAFE.PARSE_DATE('%Y-%m-%d', campaign_start_date),
            SAFE.PARSE_DATE('%m/%d/%Y', SPLIT(campaign_start_date, ' ')[OFFSET(0)])
        ) AS campaign_start_date,
        COALESCE(
            SAFE.PARSE_DATE('%Y-%m-%d', campaign_end_date),
            SAFE.PARSE_DATE('%m/%d/%Y', SPLIT(campaign_end_date, ' ')[OFFSET(0)])
        ) AS campaign_end_date,

        -- Measures
        COALESCE(CAST(unique_reach__total_reach AS INTEGER), 0) AS reach,
        COALESCE(CAST(unique_reach__average_impression_frequency AS NUMERIC), 0) AS frequency,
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
