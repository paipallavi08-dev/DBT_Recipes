{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'amazon_dsp',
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
    SELECT * FROM {{ ref('fct_ias__adgroup__verification') }}
),

amazon_dsp_data AS (
    SELECT * FROM {{ ref('fct_amazon_dsp__ad') }}
),

delivery_data AS (
    SELECT DISTINCT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id
        
    FROM amazon_dsp_data
),

verification_data AS (

    SELECT
        event_date,
        dsp_placement_line_item_id,

        -- Verification Metrics
        SUM(impressions) AS impressions,
        SUM(impressions_viewable) AS impressions_viewable,
        SUM(measured_impressions) AS impressions_measurable,
        SUM(tracked_ads) AS tracked_ads,
        SUM(measured_ads) AS measured_ads,
        SUM(brand_suitability_blocked_ads) AS brand_suitability_blocked_ads,
        SUM(brand_suitability_failed_ads) AS brand_suitability_failed_ads

    FROM ias_data
    {{ dbt_measure_utils.group_by (n = 2) }}
),

joined_verification_delivery_data AS (
    SELECT

        amzn.event_date,

        amzn.advertiser_id,

        amzn.campaign_id,

        amzn.media_buy_id,

        amzn.creative_id,

        -- Verification Metrics
        SUM(ias.impressions) AS impressions,
        SUM(ias.impressions_viewable) AS impressions_viewable,
        SUM(ias.impressions_measurable) AS impressions_measurable,
        SUM(ias.tracked_ads) AS tracked_ads,
        SUM(ias.measured_ads) AS measured_ads,
        SUM(ias.brand_suitability_blocked_ads) AS brand_suitability_blocked_ads,
        SUM(ias.brand_suitability_failed_ads) AS brand_suitability_failed_ads

    FROM verification_data AS ias
            INNER JOIN delivery_data AS amzn
                ON
                    ias.event_date = amzn.event_date
                    AND ias.dsp_placement_line_item_id = amzn.creative_id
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
