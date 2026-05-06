{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "twitter_ads"],
        enabled = var('include_twitter_ads', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_twitter_ads', 'raw_twitter-ads_campaign-reach-and-frequency_*') }}
),

transformations AS (
    SELECT

        -- Advertiser
        CAST(account_id AS STRING) AS advertiser_id,
        CAST(account_name AS STRING) AS advertiser_name,
        CAST(account_timezone AS STRING) AS advertiser_timezone,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(DATETIME(date) AS DATE) AS campaign_start_date,
        CAST(DATETIME(end_time) AS DATE) AS campaign_end_date,

        -- Measures
        COALESCE(CAST(total_audience_reach AS INTEGER), 0) AS reach,
        COALESCE(CAST(average_frequency AS NUMERIC), 0) AS frequency,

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
