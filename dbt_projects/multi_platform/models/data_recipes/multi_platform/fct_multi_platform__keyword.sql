{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'apple_search_ads',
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
    {% set google_ads_table = ref('fct_google_ads__keyword') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('fct_microsoft_ads__keyword') %}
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

{% if var('include_apple_search_ads', false) %}
    apple_search_ads AS (

        SELECT

            -- Platform
            {{ dbt_measure_utils.generate_surrogate_key(["'Apple Search Ads'"]) }} AS platform_id,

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

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Cost Metrics
            costs,

            -- Delivery Metrics
            clicks,
            impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            post_impression_conversions,

            -- Search Metrics
            CAST(NULL AS NUMERIC) AS search_impression_share,
            CAST(NULL AS NUMERIC) AS search_lost_impression_share_rank,
            CAST(NULL AS NUMERIC) AS search_lost_top_impression_share_budget,
            CAST(NULL AS NUMERIC) AS search_lost_absolute_top_impression_share_budget,
            CAST(NULL AS NUMERIC) AS total_impression,
            CAST(NULL AS NUMERIC) AS total_impression_lost_by_rank,
            CAST(NULL AS NUMERIC) AS total_impression_lost_by_budget,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_apple_search_ads__keyword") }}

    ),
{% endif %}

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

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Cost Metrics
            costs,

            -- Delivery Metrics
            clicks,
            impressions,
            impressions_viewable,
            gmail_clicks_to_website,
            gmail_forwards,
            gmail_saves,

            -- Conversion Metrics
            conversions,
            conversions_value,
            post_impression_conversions,

            -- Search Metrics
            search_impression_share,
            search_lost_impression_share_rank,
            search_lost_top_impression_share_budget,
            search_lost_absolute_top_impression_share_budget,
            total_impression,
            total_impression_lost_by_rank,
            total_impression_lost_by_budget,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_ads__keyword") }}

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

            -- Media Buy
            media_buy_id,

            -- Device
            device_id,

            -- Keyword
            keyword_id,

            -- Currency
            CAST(NULL AS STRING) AS currency,

            -- Exchange
            'N/A' AS exchange_id,
            
            -- Cost Metrics
            costs,

            -- Delivery Metrics
            clicks,
            impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            post_impression_conversions,

            -- Search Metrics
            CAST(NULL AS NUMERIC) AS search_impression_share,
            CAST(NULL AS NUMERIC) AS search_lost_impression_share_rank,
            CAST(NULL AS NUMERIC) AS search_lost_top_impression_share_budget,
            CAST(NULL AS NUMERIC) AS search_lost_absolute_top_impression_share_budget,
            CAST(NULL AS NUMERIC) AS total_impression,
            CAST(NULL AS NUMERIC) AS total_impression_lost_by_rank,
            CAST(NULL AS NUMERIC) AS total_impression_lost_by_budget,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_sa360__keyword") }}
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

            -- Media Buy
            media_buy_id,

            -- Device
            device_id,

            -- Keyword
            keyword_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Cost Metrics
            SUM(costs) AS costs,

            -- Delivery Metrics
            SUM(clicks) AS clicks,
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,

            -- Search Metrics
            CAST(NULL AS NUMERIC) AS search_impression_share,
            CAST(NULL AS NUMERIC) AS search_lost_impression_share_rank,
            CAST(NULL AS NUMERIC) AS search_lost_top_impression_share_budget,
            CAST(NULL AS NUMERIC) AS search_lost_absolute_top_impression_share_budget,
            CAST(NULL AS NUMERIC) AS total_impression,
            CAST(NULL AS NUMERIC) AS total_impression_lost_by_rank,
            CAST(NULL AS NUMERIC) AS total_impression_lost_by_budget,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_microsoft_ads__keyword_conversion") }}
        {{ dbt_measure_utils.group_by (n = 9) }}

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
        'impressions_viewable',
        'gmail_clicks_to_website',
        'gmail_forwards',
        'gmail_saves',
        'conversions',
        'conversions_value',
        'post_impression_conversions',
        'total_impression',
        'total_impression_lost_by_rank',
        'total_impression_lost_by_budget'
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
            fct.impressions_viewable,
            fct.gmail_clicks_to_website,
            fct.gmail_forwards,
            fct.gmail_saves,

            -- Conversion Metrics
            fct.post_impression_conversions,
            fct.conversions,
            fct.conversions_value AS conversions_value_local,
            SAFE_DIVIDE(fct.conversions_value, dim_fx.exchange_rate) AS conversions_value_base,

            -- Search Metrics
            fct.search_impression_share,
            fct.search_lost_impression_share_rank,
            fct.search_lost_top_impression_share_budget,
            fct.search_lost_absolute_top_impression_share_budget,
            fct.total_impression,
            fct.total_impression_lost_by_rank,
            fct.total_impression_lost_by_budget,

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
        'currency_local',
        'exchange_id'
    ]) }} AS unique_identifier_key,
    *
FROM add_fx_metrics
