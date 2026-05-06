{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'google_dv360',
    'google_ads'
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

dim_platform AS (
    SELECT
        platform_id,
        platform,
        medium
    FROM {{ ref("dim_multi_platform__platform") }}
),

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

            -- Audience
            audience_id,

            -- Currency
            currency,

            -- Delivery Metrics
            impressions,
            clicks,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            video_starts,

            -- Cost Metrics
            costs,
            media_cost,
            revenue,

            -- Conversion Metrics
            conversions,
            post_click_conversions,
            post_impression_conversions,
            CAST(NULL AS INTEGER) AS interactions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_dv360__adgroup__audience") }}
        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google DV360'

    ),
{% endif %}

{% if var('include_google_ads', false) %}
    google_ads AS (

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

            -- Audience
            audience_id,

            -- Currency
            currency,

            -- Delivery Metrics
            impressions,
            clicks,

            -- Video Metrics
            CAST(NULL AS INTEGER) AS video_completions_25_perc,
            CAST(NULL AS INTEGER) AS video_completions_50_perc,
            CAST(NULL AS INTEGER) AS video_completions_75_perc,
            CAST(NULL AS INTEGER) AS video_completions,
            CAST(NULL AS INTEGER) AS video_starts,

            -- Cost Metrics
            costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS post_click_conversions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            interactions,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_ads__adgroup__audience") }}
        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google Ads'

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

filtered_nonzero_metrics AS (
    SELECT * FROM unioned
    WHERE {{ filter_if_all_null_or_zero([
        'impressions',
        'clicks',
        'video_completions_25_perc',
        'video_completions_50_perc',
        'video_completions_75_perc',
        'video_completions',
        'video_starts',
        'costs',
        'media_cost',
        'revenue',
        'conversions',
        'post_click_conversions',
        'post_impression_conversions',
        'interactions'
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

            -- Audience
            fct.audience_id,

            -- Currency, Financial and Conversion Metrics
            fct.currency AS currency_local,
            dim_fx.target_currency AS currency_base,

            -- Delivery Metrics
            fct.impressions,

            -- Engagement Metrics
            fct.clicks,

            -- Cost Metrics
            fct.costs AS costs_local,
            SAFE_DIVIDE(fct.costs, dim_fx.exchange_rate) AS costs_base,
            fct.media_cost AS media_cost_local,
            SAFE_DIVIDE(fct.media_cost, dim_fx.exchange_rate) AS media_cost_base,

            -- Revenue Metrics
            fct.revenue AS revenue_local,
            SAFE_DIVIDE(fct.revenue, dim_fx.exchange_rate) AS revenue_base,

            -- Video Metrics
            fct.video_completions_25_perc,
            fct.video_completions_50_perc,
            fct.video_completions_75_perc,
            fct.video_completions,
            fct.video_starts,

            -- Conversion Metrics
            fct.conversions,
            fct.post_click_conversions,
            fct.post_impression_conversions,
            fct.interactions,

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
        'audience_id',
        'currency_local'
    ]) }} AS unique_identifier_key,
    *
FROM add_fx_metrics
