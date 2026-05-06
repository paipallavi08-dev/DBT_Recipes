{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'facebook_ads',
    'tiktok',
    'snapchat'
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

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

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
            SUM(impressions) AS impressions,

            -- Engagement Metrics
            SUM(social_clicks) AS clicks,
            SUM(link_clicks) AS link_clicks,
            SUM(estimated_ad_recall_rate) AS estimated_ad_recall_rate,
            SUM(estimated_ad_recallers) AS estimated_ad_recallers,
            SUM(social_post_engagement) AS engagements,
            SUM(page_engagements) AS page_engagements,
            SUM(store_visits) AS store_visits,
            SUM(landing_page_views) AS landing_page_views,
            SUM(leads) AS leads,

            -- Cost Metrics
            SUM(costs) AS costs,

            -- Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            SUM(video_average_duration_seconds) AS average_video_duration,
            SUM(video_thruplay) AS video_thruplay,
            SUM(video_views) AS video_views,
            SUM(views_15_seconds) AS video_views_15_seconds,
            SUM(views_30_seconds) AS video_views_30_seconds,
            SUM(video_plays) AS video_starts,

            -- App Metrics
            SUM(app_installs_1_day_click) AS app_installs_1_day_click,
            SUM(app_installs_7_day_click) AS app_installs_7_day_click,
            SUM(app_installs_28_day_click) AS app_installs_28_day_click,
            SUM(mobile_app_installs) AS app_installs,
            SUM(mobile_purchase) AS mobile_purchase,

            -- Social Metrics
            SUM(social_app_installs) AS social_app_installs,
            SUM(social_post_comments) AS social_post_comments,
            SUM(social_post_reactions) AS social_post_reactions,
            SUM(social_post_shares) AS social_post_shares,
            SUM(social_event_responses) AS social_event_responses,
            SUM(social_page_likes) AS social_page_likes,

            -- Conversion Metrics
            SUM(conversions) AS conversions,

            -- Revenue Metrics
            SUM(revenue) AS revenue,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_facebook_ads__ad_conversion__age_gender") }} AS facebook_ads

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Meta Ads'

        {{ dbt_measure_utils.group_by (n = 9) }}

    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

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
            SUM(impressions) AS impressions,

            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS estimated_ad_recall_rate,
            CAST(NULL AS INTEGER) AS estimated_ad_recallers,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS page_engagements,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS leads,

            -- Cost Metrics
            SUM(costs) AS costs,

            -- Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS video_thruplay,
            SUM(video_views) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            CAST(NULL AS INTEGER) AS video_views_30_seconds,
            CAST(NULL AS INTEGER) AS video_starts,

            -- App Metrics
            CAST(NULL AS INTEGER) AS app_installs_1_day_click,
            CAST(NULL AS INTEGER) AS app_installs_7_day_click,
            CAST(NULL AS INTEGER) AS app_installs_28_day_click,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS mobile_purchase,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_app_installs,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_event_responses,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Conversion Metrics
            SUM(conversions) AS conversions,

            -- Revenue Metrics
            CAST(NULL AS NUMERIC) AS revenue,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_tiktok__ad_conversion__age_gender") }} AS tiktok

        INNER JOIN dim_platform
            ON dim_platform.platform = 'TikTok'

        {{ dbt_measure_utils.group_by (n = 9) }}

    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT

            -- Platform
            dim_platform.platform_id,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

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
            SUM(impressions) AS impressions,

            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS estimated_ad_recall_rate,
            CAST(NULL AS INTEGER) AS estimated_ad_recallers,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS page_engagements,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS leads,

            -- Cost Metrics
            SUM(costs) AS costs,

            -- Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS video_thruplay,
            SUM(video_views) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            CAST(NULL AS INTEGER) AS video_views_30_seconds,
            CAST(NULL AS INTEGER) AS video_starts,

            -- App Metrics
            CAST(NULL AS INTEGER) AS app_installs_1_day_click,
            CAST(NULL AS INTEGER) AS app_installs_7_day_click,
            CAST(NULL AS INTEGER) AS app_installs_28_day_click,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS mobile_purchase,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_app_installs,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_event_responses,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Conversion Metrics
            CAST(NULL AS INTEGER) AS conversions,

            -- Revenue Metrics
            CAST(NULL AS NUMERIC) AS revenue,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_snapchat__ad__age_gender") }} AS snapchat

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Snapchat'

        {{ dbt_measure_utils.group_by (n = 9) }}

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
        'link_clicks',
        'estimated_ad_recall_rate',
        'estimated_ad_recallers',
        'engagements',
        'page_engagements',
        'store_visits',
        'landing_page_views',
        'leads',
        'costs',
        'video_completions_25_perc',
        'video_completions_50_perc',
        'video_completions_75_perc',
        'video_completions',
        'average_video_duration',
        'video_thruplay',
        'video_views',
        'video_views_15_seconds',
        'video_views_30_seconds',
        'video_starts',
        'app_installs_1_day_click',
        'app_installs_7_day_click',
        'app_installs_28_day_click',
        'app_installs',
        'mobile_purchase',
        'social_app_installs',
        'social_post_comments',
        'social_post_reactions',
        'social_post_shares',
        'social_event_responses',
        'social_page_likes',
        'conversions',
        'revenue'
    ]) }}
),

add_fx_metrics AS (

        SELECT

            -- Platform
            fct.platform_id,

            -- Date
            fct.event_date,

            -- Entity Hierarchy
            fct.entity_hierarchy_id,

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

            -- Currency, Financial and Conversion Metrics
            fct.currency AS currency_local,
            dim_fx.target_currency AS currency_base,

            -- Delivery Metrics
            fct.impressions,

            -- Engagement Metrics
            fct.clicks,
            fct.link_clicks,
            fct.estimated_ad_recall_rate,
            fct.estimated_ad_recallers,
            fct.engagements,
            fct.page_engagements,
            fct.store_visits,
            fct.landing_page_views,
            fct.leads,

            -- Cost Metrics
            fct.costs AS costs_local,
            SAFE_DIVIDE(fct.costs, dim_fx.exchange_rate) AS costs_base,

            -- Video Metrics
            fct.video_completions_25_perc,
            fct.video_completions_50_perc,
            fct.video_completions_75_perc,
            fct.video_completions,
            fct.average_video_duration,
            fct.video_thruplay,
            fct.video_views,
            fct.video_views_15_seconds,
            fct.video_views_30_seconds,
            fct.video_starts,

            -- App Metrics
            fct.app_installs_1_day_click,
            fct.app_installs_7_day_click,
            fct.app_installs_28_day_click,
            fct.app_installs,
            fct.mobile_purchase,

            -- Social Metrics
            fct.social_app_installs,
            fct.social_post_comments,
            fct.social_post_reactions,
            fct.social_post_shares,
            fct.social_event_responses,
            fct.social_page_likes,

            -- Conversion Metrics
            fct.conversions,

            -- Revenue Metrics
            fct.revenue AS revenue_local,
            SAFE_DIVIDE(fct.revenue, dim_fx.exchange_rate) AS revenue_base,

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
