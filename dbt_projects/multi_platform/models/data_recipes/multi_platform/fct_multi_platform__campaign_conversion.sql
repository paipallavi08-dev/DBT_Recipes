{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'google_ads',
    'google_sa360',
    'microsoft_ads'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

/*
google_ads_table and microsoft_ads_table variables are used in the sa360 cte
to avoid any compilation error while using ref() within a conditional block 
in sa360_site_exclusions macro
*/

{% if var('include_google_ads', false) %}
    {% set google_ads_table = ref('fct_google_ads__campaign_conversion') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('fct_microsoft_ads__campaign_conversion') %}
{% else %}
    {% set microsoft_ads_table = none %}
{% endif %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform"] + platforms,
        enabled = is_enabled
    )
}}

WITH

{% if var('include_google_ads', false) %}
    google_ads AS (

        SELECT

            -- Platform
            {{ dbt_measure_utils.generate_surrogate_key(["'Google Ads'"]) }} AS platform_id,

            -- Date
            event_date,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Device
            device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Cost Metrics
            CAST(NULL AS NUMERIC) AS costs,
            revenue,

            -- Delivery Metrics
            CAST(NULL AS NUMERIC) AS clicks,
            CAST(NULL AS NUMERIC) AS impressions,

            -- Conversion Metrics
            conversions,
            post_impression_conversions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_ads__campaign_conversion") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            -- Platform
            {{ dbt_measure_utils.generate_surrogate_key(["'Google SA360'"]) }} AS platform_id,

            -- Date
            event_date,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Device
            device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Cost Metrics
            CAST(NULL AS NUMERIC) AS costs,
            revenue,

            -- Delivery Metrics
            CAST(NULL AS NUMERIC) AS clicks,
            CAST(NULL AS NUMERIC) AS impressions,

            -- Conversion Metrics
            conversions,
            post_impression_conversions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_sa360__campaign_conversion") }}
        WHERE
            1 = 1
            {{- sa360_site_exclusions(google_ads_table=google_ads_table, microsoft_ads_table=microsoft_ads_table) }}
    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            -- Platform
            {{ dbt_measure_utils.generate_surrogate_key(["'Microsoft Ads'"]) }} AS platform_id,

            -- Date
            event_date,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Device
            device_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Cost Metrics
            costs,
            revenue,

            -- Delivery Metrics
            clicks,
            impressions,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_microsoft_ads__campaign_conversion") }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

filtered_nonzero_metrics AS (
    SELECT * FROM unioned
    WHERE {{ filter_if_all_null_or_zero([
        'costs',
        'revenue',
        'clicks',
        'impressions',
        'conversions',
        'post_impression_conversions'
    ]) }}
),

add_fx_metrics AS (
    SELECT

        -- Platform
        fct.platform_id,

        -- Date
        fct.event_date,

        -- Advertiser
        fct.advertiser_id,

        -- Campaign
        fct.campaign_id,

        -- Device
        fct.device_id,

        -- Conversion
        fct.conversion_id,

        -- Exchange
        fct.exchange_id,

        -- Currency & Financial Metrics
        fct.currency AS currency_local,
        dim_fx.target_currency AS currency_base,

        fct.costs AS costs_local,
        SAFE_DIVIDE(fct.costs, dim_fx.exchange_rate) AS costs_base,

        fct.revenue AS revenue_local,
        SAFE_DIVIDE(fct.revenue, dim_fx.exchange_rate) AS revenue_base,

        -- Delivery Metrics
        fct.clicks,
        fct.impressions,

        -- Conversion Metrics
        fct.conversions,
        fct.post_impression_conversions,

        -- Metadata
        fct.insertion_timestamp

    FROM filtered_nonzero_metrics fct

    LEFT JOIN {{ ref('dim_exchange_rate') }} AS dim_fx
        ON
            dim_fx.target_currency = '{{ var('base_currency', 'USD') }}'
            AND fct.currency = dim_fx.source_currency
            AND fct.event_date >= dim_fx.valid_from
            AND fct.event_date < dim_fx.valid_to
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'platform_id',
        'event_date',
        'advertiser_id',
        'campaign_id',
        'device_id',
        'conversion_id',
        'currency_local',
        'exchange_id'
    ]) }} AS unique_identifier_key,
    *
FROM add_fx_metrics
