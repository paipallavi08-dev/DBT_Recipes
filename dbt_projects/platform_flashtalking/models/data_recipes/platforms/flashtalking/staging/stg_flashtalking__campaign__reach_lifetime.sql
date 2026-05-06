{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "flashtalking"],
        enabled = var('include_flashtalking', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_flashtalking', 'raw_flashtalking_campaign-reach-and-frequency_*') }}
),

transformations AS (
    SELECT
        -- Advertiser
        CAST(advertiserid AS STRING) AS advertiser_id,
        CAST(advertisername AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaignid AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,
        CAST(campaignstartdate AS DATE) AS campaign_start_date,
        CAST(campaignenddate AS DATE) AS campaign_end_date,

        -- Measures
        COALESCE(CAST(uniqueusers AS INTEGER), 0) AS reach,
        COALESCE(CAST(frequency AS NUMERIC), 0) AS frequency,
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressionsdelivered AS INTEGER), 0) AS impressions,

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
