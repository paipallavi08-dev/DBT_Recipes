{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'facebook_ads',
    'ias'
] %}
{% set is_enabled = check_any_platform_enabled(platforms, 'all') %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform"] + platforms,
        enabled = is_enabled
    )
}}

WITH

ias_data AS (
    SELECT * FROM {{ ref('fct_ias__ad__fb_viewability') }}
),

facebook_data AS (
    SELECT * FROM {{ ref('fct_facebook_ads__ad_conversion__device') }}
),

delivery_data AS (
    SELECT DISTINCT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id
        
    FROM facebook_data
),

verification_data AS (

    SELECT
        event_date,
        meta_campaign_id,
        meta_creative_id,

        -- Verification Metrics
        SUM(impressions) AS impressions,
        SUM(tracked_ads) AS tracked_ads

    FROM ias_data
    {{ dbt_measure_utils.group_by (n = 3) }}
),

joined_verification_delivery_data AS (
    SELECT

        meta.event_date,

        meta.advertiser_id,

        meta.campaign_id,

        meta.media_buy_id,

        meta.creative_id,

        -- Verification Metrics
        SUM(ias.impressions) AS impressions,
        SUM(ias.tracked_ads) AS tracked_ads

    FROM verification_data AS ias
            INNER JOIN delivery_data AS meta
                ON
                    ias.event_date = meta.event_date
                    AND ias.meta_campaign_id = meta.campaign_id
                    AND ias.meta_creative_id = meta.creative_id
    {{ dbt_measure_utils.group_by (n = 5) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM joined_verification_delivery_data
