{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'amazon_dsp',
    'facebook_ads',
    'google_dv360'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform"] + platforms,
        enabled = is_enabled and var('include_ias', false)
    )
}}

WITH

dim_platform AS (
    SELECT
        platform_id,
        platform
    FROM {{ ref("dim_multi_platform__platform") }}
),

{% if var('include_amazon_dsp', false) %}
    amazon_dsp AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Date
            event_date,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Verification Metrics
            SUM(impressions) AS impressions,
            SUM(impressions_viewable) AS impressions_viewable,
            SUM(impressions_measurable) AS impressions_measurable,
            SUM(tracked_ads) AS tracked_ads,
            SUM(measured_ads) AS measured_ads,
            SUM(brand_suitability_blocked_ads) AS brand_suitability_blocked_ads,
            SUM(brand_suitability_failed_ads) AS brand_suitability_failed_ads,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_ias_amazon_dsp__ad__verification") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Amazon DSP'

        {{ dbt_measure_utils.group_by (n = 6) }}

    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Date
            event_date,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Verification Metrics
            SUM(impressions) AS impressions,
            SUM(impressions_viewable) AS impressions_viewable,
            SUM(impressions_measurable) AS impressions_measurable,
            SUM(tracked_ads) AS tracked_ads,
            SUM(measured_ads) AS measured_ads,
            SUM(brand_suitability_blocked_ads) AS brand_suitability_blocked_ads,
            SUM(brand_suitability_failed_ads) AS brand_suitability_failed_ads,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_ias_google_dv360__ad__verification") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google DV360'

        {{ dbt_measure_utils.group_by (n = 6) }}

    ),
{% endif %}

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Date
            event_date,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Verification Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            SUM(tracked_ads) AS tracked_ads,
            CAST(NULL AS INTEGER) AS measured_ads,
            CAST(NULL AS INTEGER) AS brand_suitability_blocked_ads,
            CAST(NULL AS INTEGER) AS brand_suitability_failed_ads,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_ias_facebook_ads__ad__verification") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Meta Ads'

        {{ dbt_measure_utils.group_by (n = 6) }}

    ),
{% endif %}


unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'platform_id',
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id'
    ]) }} AS unique_identifier_key,
    *
FROM unioned
