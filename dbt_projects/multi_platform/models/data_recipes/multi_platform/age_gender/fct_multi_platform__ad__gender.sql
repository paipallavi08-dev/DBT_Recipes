{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'twitter_ads'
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

{% if var('include_twitter_ads', false) %}
    twitter_ads AS (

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

            -- Platform Attributes
            platform_attributes_id,

            -- Currency
            currency,

            -- Delivery Metrics
            impressions,
            clicks,
            video_views,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,

            -- Cost Metrics
            costs,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_twitter_ads__ad__gender") }}
        INNER JOIN dim_platform
            ON dim_platform.platform = 'Twitter'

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
        'video_views',
        'video_completions_25_perc',
        'video_completions_50_perc',
        'video_completions_75_perc',
        'video_completions',
        'costs'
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

        -- Creative
        fct.creative_id,

        -- Platform Attributes
        fct.platform_attributes_id,

        -- Currency
        fct.currency AS currency_local,
        dim_fx.target_currency AS currency_base,

        -- Delivery Metrics
        fct.impressions,

        -- Engagement Metrics
        fct.clicks,

        -- Cost Metrics
        fct.costs AS costs_local,
        SAFE_DIVIDE(fct.costs, dim_fx.exchange_rate) AS costs_base,

        -- Video Metrics
        fct.video_completions_25_perc,
        fct.video_completions_50_perc,
        fct.video_completions_75_perc,
        fct.video_completions,
        fct.video_views,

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
        'creative_id',
        'platform_attributes_id',
        'currency_local'
    ]) }} AS unique_identifier_key,
    *
FROM add_fx_metrics
