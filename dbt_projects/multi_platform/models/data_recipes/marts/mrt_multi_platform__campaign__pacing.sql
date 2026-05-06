{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'adform',
    'adglow',
    'adjust',
    'amazon_dsp',
    'apple_search_ads',
    'criteo',
    'facebook_ads',
    'flashtalking',
    'gemius',
    'google_ads',
    'google_ads_youtube',
    'google_sa360',
    'google_cm360',
    'google_dv360',
    'google_dv360_youtube',
    'line_ads',
    'linkedin',
    'microsoft_ads',
    'pinterest',
    'reddit',
    'sklik',
    'snapchat',
    'teads',
    'tiktok',
    'ttd',
    'twitter_ads',
    'xandr'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform", "pacing"] + platforms,
        enabled = is_enabled
    )
}}
WITH

fct_multi_platform__ad AS (
    SELECT
        campaign_id,
        currency_local,
        SUM(costs_local) AS costs_local
    FROM {{ ref('fct_multi_platform__ad') }}
    {{ dbt_measure_utils.group_by (n = 2) }}
),

dim_multi_platform__campaign AS (
    SELECT * FROM {{ ref('dim_multi_platform__campaign') }}
),

joined_fct_ad_dim_cmpgn AS (
    SELECT

        -- Campaign
        fct.campaign_id,
        cmpgn.campaign_name,
        cmpgn.campaign_budget,
        cmpgn.campaign_start_date,
        cmpgn.campaign_end_date,

        -- Currency
        fct.currency_local,

        -- Cost Metrics
        fct.costs_local

    FROM fct_multi_platform__ad fct
    LEFT JOIN dim_multi_platform__campaign cmpgn
        ON fct.campaign_id = cmpgn.campaign_id
)

SELECT
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM joined_fct_ad_dim_cmpgn
