{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set fct1_platforms = [
    'facebook_ads',
    'tiktok',
    'snapchat'
] %}

{% set fct2_platforms = [
    'google_ads',
    'google_ads_youtube',
    'google_sa360'
] %}

{% set fct3_platforms = [
    'google_ads',
    'google_ads_youtube',
    'google_sa360'
] %}

{% set fct4_platforms = [
    'google_dv360_youtube',
    'microsoft_ads'
] %}

{% set fct5_platforms = [
    'twitter_ads'
] %}

{% set fct6_platforms = [
    'twitter_ads'
] %}

{% set fct1_enabled = check_any_platform_enabled(fct1_platforms) %}
{% set fct2_enabled = check_any_platform_enabled(fct2_platforms) %}
{% set fct3_enabled = check_any_platform_enabled(fct3_platforms) %}
{% set fct4_enabled = check_any_platform_enabled(fct4_platforms) %}
{% set fct5_enabled = check_any_platform_enabled(fct5_platforms) %}
{% set fct6_enabled = check_any_platform_enabled(fct6_platforms) %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform"] + fct1_platforms + fct2_platforms + fct3_platforms + fct4_platforms + fct5_platforms + fct6_platforms,
        enabled = (fct1_enabled or fct2_enabled or fct3_enabled or fct4_enabled or fct5_enabled or fct6_enabled)
    )
}}

WITH

{% if fct1_enabled %}
    fct1 AS (
        SELECT
            -- Platform
            platform_id,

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
            currency_local,
            currency_base,

            -- Delivery Metrics
            impressions,

            -- Engagement Metrics
            clicks,
            link_clicks,
            estimated_ad_recall_rate,
            estimated_ad_recallers,
            engagements,
            page_engagements,
            store_visits,
            landing_page_views,
            leads,

            -- Cost Metrics
            costs_local,
            costs_base,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            average_video_duration,
            video_thruplay,
            video_views,
            video_views_15_seconds,
            video_views_30_seconds,
            video_starts,

            -- App Metrics
            app_installs_1_day_click,
            app_installs_7_day_click,
            app_installs_28_day_click,
            app_installs,
            mobile_purchase,

            -- Social Metrics
            social_app_installs,
            social_post_comments,
            social_post_reactions,
            social_post_shares,
            social_event_responses,
            social_page_likes,

            -- Conversion Metrics
            conversions,

            -- Revenue Metrics
            revenue_local,
            revenue_base,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_multi_platform__ad__age_gender") }}

    ),
{% endif %}

{% if fct2_enabled %}
    fct2 AS (
        SELECT
            -- Platform
            platform_id,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            'N/A' AS creative_id,

            -- Platform Attributes
            platform_attributes_id,

            -- Currency
            currency_local,
            currency_base,

            -- Delivery Metrics
            impressions,

            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS estimated_ad_recall_rate,
            CAST(NULL AS INTEGER) AS estimated_ad_recallers,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS page_engagements,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS leads,

            -- Cost Metrics
            costs_local,
            costs_base,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS video_thruplay,
            video_views,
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
            CAST(NULL AS NUMERIC) AS conversions,

            -- Revenue Metrics
            CAST(NULL AS NUMERIC) AS revenue_local,
            CAST(NULL AS NUMERIC) AS revenue_base,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_multi_platform__adgroup__age") }}

    ),
{% endif %}

{% if fct3_enabled %}
    fct3 AS (
        SELECT
            -- Platform
            platform_id,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            'N/A' AS creative_id,

            -- Platform Attributes
            platform_attributes_id,

            -- Currency
            currency_local,
            currency_base,

            -- Delivery Metrics
            impressions,

            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS estimated_ad_recall_rate,
            CAST(NULL AS INTEGER) AS estimated_ad_recallers,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS page_engagements,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS leads,

            -- Cost Metrics
            costs_local,
            costs_base,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS video_thruplay,
            video_views,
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
            CAST(NULL AS NUMERIC) AS conversions,

            -- Revenue Metrics
            CAST(NULL AS NUMERIC) AS revenue_local,
            CAST(NULL AS NUMERIC) AS revenue_base,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_multi_platform__adgroup__gender") }} AS gads_gender

    ),
{% endif %}

{% if fct4_enabled %}
    fct4 AS (
        SELECT
            -- Platform
            platform_id,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

            -- Advertiser
            advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            'N/A' AS creative_id,

            -- Platform Attributes
            platform_attributes_id,

            -- Currency
            currency_local,
            currency_base,

            -- Delivery Metrics
            impressions,

            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS estimated_ad_recall_rate,
            CAST(NULL AS INTEGER) AS estimated_ad_recallers,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS page_engagements,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS leads,

            -- Cost Metrics
            costs_local,
            costs_base,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS video_thruplay,
            video_views,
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
            conversions,

            -- Revenue Metrics
            revenue_local,
            revenue_base,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_multi_platform__adgroup__age_gender") }}

    ),
{% endif %}

{% if fct5_enabled %}
    fct5 AS (
        SELECT
            -- Platform
            platform_id,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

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
            currency_local,
            currency_base,

            -- Delivery Metrics
            impressions,

            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS estimated_ad_recall_rate,
            CAST(NULL AS INTEGER) AS estimated_ad_recallers,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS page_engagements,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS leads,

            -- Cost Metrics
            costs_local,
            costs_base,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS video_thruplay,
            video_views,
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
            CAST(NULL AS NUMERIC) AS conversions,

            -- Revenue Metrics
            CAST(NULL AS NUMERIC) AS revenue_local,
            CAST(NULL AS NUMERIC) AS revenue_base,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_multi_platform__ad__age") }}

    ),
{% endif %}

{% if fct6_enabled %}
    fct6 AS (
        SELECT
            -- Platform
            platform_id,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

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
            currency_local,
            currency_base,

            -- Delivery Metrics
            impressions,

            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS estimated_ad_recall_rate,
            CAST(NULL AS INTEGER) AS estimated_ad_recallers,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS page_engagements,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS leads,

            -- Cost Metrics
            costs_local,
            costs_base,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS video_thruplay,
            video_views,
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
            CAST(NULL AS NUMERIC) AS conversions,

            -- Revenue Metrics
            CAST(NULL AS NUMERIC) AS revenue_local,
            CAST(NULL AS NUMERIC) AS revenue_base,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_multi_platform__ad__gender") }}

    ),
{% endif %}

unioned AS (
  {{
    union_ctes(
      ctes = (
        ([] if not fct1_enabled else ['fct1'])
        + ([] if not fct2_enabled else ['fct2'])
        + ([] if not fct3_enabled else ['fct3'])
        + ([] if not fct4_enabled else ['fct4'])
        + ([] if not fct5_enabled else ['fct5'])
        + ([] if not fct6_enabled else ['fct6'])
      )
    )
  }}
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
FROM unioned
