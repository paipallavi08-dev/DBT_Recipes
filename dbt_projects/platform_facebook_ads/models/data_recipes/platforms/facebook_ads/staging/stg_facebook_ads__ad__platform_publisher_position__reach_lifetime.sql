{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "facebook_ads"],
        enabled = var('include_facebook_ads', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_facebook_ads', 'raw_facebook-ads_ad-reach-lifetime-platform-publisher-and-position_*') }}
),

transformations AS (
    SELECT
        -- Advertiser
        CAST(account_id AS STRING) AS advertiser_id,
        CAST(account_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(DATETIME(campaign_start_time) AS DATE) AS campaign_start_date,

        -- Media Buy
        CAST(adset_id AS STRING) AS media_buy_id,
        CAST(adset_name AS STRING) AS media_buy_name,

        -- Creative
        CAST(ad_id AS STRING) AS creative_id,
        CAST(ad_name AS STRING) AS creative_name,

        --Platform
        CAST(publisher_platform AS STRING) AS publisher_platform,
        CAST(platform_position AS STRING) AS platform_position,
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
            'media_buy_id',
            'creative_id',
            'publisher_platform',
            'platform_position',
            'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
