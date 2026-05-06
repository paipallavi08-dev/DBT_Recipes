{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'google_ads',
    'microsoft_ads'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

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

            -- Media Buy
            media_buy_id,

            -- Device
            device_id,

            -- Keyword
            keyword_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Cost Metrics
            CAST(NULL AS NUMERIC) AS costs,

            -- Delivery Metrics
            CAST(NULL AS NUMERIC) AS clicks,
            CAST(NULL AS NUMERIC) AS impressions,

            -- Conversion Metrics
            conversions,
            post_impression_conversions,

            -- Search Metrics
            CAST(NULL AS NUMERIC) AS search_impression_share,
            CAST(NULL AS NUMERIC) AS search_lost_impression_share_rank,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_ads__keyword_conversion") }}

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

            -- Media Buy
            media_buy_id,

            -- Device
            device_id,

            -- Keyword
            keyword_id,

            -- Conversion
            conversion_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Cost Metrics
            costs,

            -- Delivery Metrics
            clicks,
            impressions,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,

            -- Search Metrics
            CAST(NULL AS NUMERIC) AS search_impression_share,
            CAST(NULL AS NUMERIC) AS search_lost_impression_share_rank,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_microsoft_ads__keyword_conversion") }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

filtered_nonzero_metrics AS (
    SELECT * FROM unioned
    WHERE {{ filter_if_all_null_or_zero([
        'costs',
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

            -- Media Buy
            fct.media_buy_id,

            -- Device
            fct.device_id,

            -- Keyword
            fct.keyword_id,

            -- Conversion
            fct.conversion_id,

            -- Exchange
            fct.exchange_id,

            -- Currency & Financial Metrics
            fct.currency AS currency_local,
            dim_fx.target_currency AS currency_base,

            fct.costs AS costs_local,
            SAFE_DIVIDE(fct.costs, dim_fx.exchange_rate) AS costs_base,

            -- Delivery Metrics
            fct.clicks,
            fct.impressions,

            -- Conversion Metrics
            fct.conversions,
            fct.post_impression_conversions,

            -- Search Metrics
            fct.search_impression_share,
            fct.search_lost_impression_share_rank,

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
        'media_buy_id',
        'device_id',
        'keyword_id',
        'conversion_id',
        'currency_local',
        'exchange_id'
    ]) }} AS unique_identifier_key,
    *
FROM add_fx_metrics
