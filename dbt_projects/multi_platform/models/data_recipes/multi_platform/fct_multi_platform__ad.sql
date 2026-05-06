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
    'google_ads',
    'google_ads_youtube',
    'google_cm360',
    'google_dv360',
    'google_dv360_youtube',
    'google_sa360',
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
    'xandr',
    'gemius'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

/*
google_ads_table and microsoft_ads_table variables are used in the sa360 cte
to avoid any compilation error while using ref() within a conditional block 
in sa360_site_exclusions macro
*/

{% if var('include_google_ads', false) %}
    {% set google_ads_table = ref('fct_google_ads__ad') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('fct_microsoft_ads__ad') %}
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

dim_platform AS (
    SELECT
        platform_id,
        platform,
        medium
    FROM {{ ref("dim_multi_platform__platform") }}
),

{% if var('include_google_ads', false) %}
    google_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            impressions,
            impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,

            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            gmail_clicks_to_website,
            gmail_forwards,
            gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            CAST(NULL AS INTEGER) AS video_completions_25_perc,
            CAST(NULL AS INTEGER) AS video_completions_50_perc,
            CAST(NULL AS INTEGER) AS video_completions_75_perc,
            video_completions,
            video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            CAST(NULL AS INTEGER) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            conversions,
            conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_google_ads__ad") }} AS google_ads

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google Ads'

        WHERE
            1 = 1
            {{ google_ads_exclude_google_ads_youtube() }}

    ),
{% endif %}

{% if var('include_google_ads_youtube', false) %}
    google_ads_youtube AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,

            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            SUM(engagements) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            SUM(video_completions_25) AS video_completions_25_perc,
            SUM(video_completions_50) AS video_completions_50_perc,
            SUM(video_completions_75) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            SUM(video_views) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            SUM(video_starts) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            SUM(average_video_duration) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_google_ads_youtube__ad_video") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'YouTube Google Ads'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_adglow', false) %}
    adglow AS (
        SELECT
            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            SUM(inline_link_clicks) AS link_clicks,
            SUM(inline_link_clicks) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            SUM(page_engagements) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked,
            CAST(NULL AS INTEGER) AS clicks_booked,
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            SUM(video_25_percent_views) AS video_completions_25_perc,
            SUM(video_50_percent_views) AS video_completions_50_perc,
            SUM(video_75_percent_views) AS video_completions_75_perc,
            SUM(video_complete_views) AS video_completions,
            SUM(video_views) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            SUM(video_plays) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            SUM(video_thruplay_views) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_adglow__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Adglow'

        {{ dbt_measure_utils.group_by(n = 14) }}
    ),
{% endif %}

{% if var('include_adform', false) %}
    adform AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            {{ is_direct_buy_logic(medium = 'dim_platform.medium', site_name = 'adform_site_names.site_name') }} AS is_direct_buy,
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

            -- Site
            CAST(adform__ad.site_id AS STRING) AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            SUM(impressions_viewable) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            SUM(video_plays) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions, -- available in fct_adform__ad_conversion
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(adform__ad.insertion_timestamp) AS insertion_timestamp
        FROM {{ ref("fct_adform__ad") }} as adform__ad

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Adform'

        LEFT JOIN {{ ref("dim_adform__site") }} AS adform_site_names
            ON adform__ad.site_id = adform_site_names.site_id

        {{ dbt_measure_utils.group_by (n = 14) }}


    ),
{% endif %}

{% if var('include_adjust', false) %}
    adjust AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            CAST(NULL AS STRING) AS entity_hierarchy_id,

            -- Advertiser
            'N/A' AS advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            SUM(app_installs) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            CAST(NULL AS INTEGER) AS video_completions_25_perc,
            CAST(NULL AS INTEGER) AS video_completions_50_perc,
            CAST(NULL AS INTEGER) AS video_completions_75_perc,
            CAST(NULL AS INTEGER) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            CAST(NULL AS INTEGER) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            SUM(revenue) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_adjust__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Adjust'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_amazon_dsp', false) %}
    amazon_dsp AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            impressions,
            impressions_viewable,
            impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,

            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            video_starts,
            video_pauses,
            video_mutes,
            video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions, -- available in fct_amazon_dsp__ad_conversion
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_amazon_dsp__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Amazon DSP'



    ),
{% endif %}

{% if var('include_apple_search_ads', false) %}
    apple_search_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            SUM(app_installs) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            CAST(NULL AS INTEGER) AS video_completions_25_perc,
            CAST(NULL AS INTEGER) AS video_completions_50_perc,
            CAST(NULL AS INTEGER) AS video_completions_75_perc,
            CAST(NULL AS INTEGER) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            CAST(NULL AS INTEGER) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            SUM(post_impression_conversions) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_apple_search_ads__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Apple Search Ads'
        
        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(social_clicks) AS clicks,
            SUM(link_clicks) AS link_clicks,
            SUM(inline_link_clicks) AS inline_link_clicks,
            SUM(outbound_clicks) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            SUM(mobile_app_installs) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            SUM(social_post_engagement) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            SUM(redeems) AS redeems,
            SUM(registrations) AS registrations,
            SUM(segment_add_to_cart) AS segment_add_to_cart,
            SUM(segment_purchase) AS segment_purchase,
            SUM(segment_view_content) AS segment_view_content,
            SUM(segment_omni_purchase) AS segment_omni_purchase,
            SUM(segment_omni_add_to_cart) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            SUM(leads) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            SUM(landing_page_views) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            SUM(video_views) AS video_views,
            SUM(video_views_2_seconds) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            SUM(views_15_seconds) AS video_views_15_seconds,
            SUM(video_plays) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            SUM(video_average_duration_seconds) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            SUM(video_thruplay) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            SUM(social_post_comments) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            SUM(social_post_shares) AS social_post_shares,
            SUM(social_post_reactions) AS social_post_reactions,
            SUM(social_page_likes) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            SUM(revenue) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            SUM(actions) AS actions,
            SUM(post_impression_conversions) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            SUM(store_visits) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_facebook_ads__ad_conversion__device") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Meta Ads'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_linkedin', false) %}
    linkedin AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            leads,
            lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            social_post_comments,
            social_post_likes,
            social_post_shares,
            social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions, -- available in fct_linkedin__ad_conversion
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_linkedin__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'LinkedIn'

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,

            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            CAST(NULL AS INTEGER) AS video_completions_25_perc,
            CAST(NULL AS INTEGER) AS video_completions_50_perc,
            CAST(NULL AS INTEGER) AS video_completions_75_perc,
            CAST(NULL AS INTEGER) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            CAST(NULL AS INTEGER) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            SUM(revenue) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_microsoft_ads__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Microsoft Ads'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_pinterest', false) %}
    pinterest AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            paid_impressions AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            paid_clicks AS clicks,
            link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            total_inapp_app_install AS app_installs,
            paid_saves,
            earned_saves,
            earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            landing_page_views,
            conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            video_views AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            video_length AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            cost_per_completed_video_view,
            cost_per_at_least_95percent_completed_video_view,
            cost_per_2second_50percent_viewability_video_view,
            inapp_app_install_cost_per_action,
            pinterest_checkout_cost_per_action,
            cpm_in_dollar,
            cpm_in_micro_dollar,
            costs_in_dollar,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_pinterest__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Pinterest'

    ),
{% endif %}

{% if var('include_reddit', false) %}
    reddit AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS INTEGER) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_reddit__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Reddit'
    ),
{% endif %}

{% if var('include_sklik', false) %}
    sklik AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            SUM(video_views) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            CAST(NULL AS INTEGER) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            SUM(conversions_value) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_sklik__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Sklik'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            impressions,
            impressions_viewable,
            impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            frequency,
            earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            display_time,
            app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            video_views_15_seconds,
            video_views AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            shares AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions, -- available in fct_snapchat__ad_conversion
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_snapchat__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Snapchat'


    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            form_submissions_website,
            form_submissions_tiktok,
            form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            video_completions_25_perc,
            video_completions_50_perc,
            video_completions_75_perc,
            video_completions,
            video_views,
            video_views_2_seconds,
            video_views_6_seconds,
            video_views_15_seconds,
            video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            video_length AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            social_post_comments,
            social_post_likes,
            social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            revenue,
            cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            visits,
            result,
            engaged_views,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_tiktok__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'TikTok'

    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            {{ is_direct_buy_logic(medium = 'dim_platform.medium', site_name = 'cm360_site_names.site_name') }} AS is_direct_buy,

            -- Date
            google_cm360__ad.event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            google_cm360__ad.advertiser_id,

            -- Campaign
            google_cm360__ad.campaign_id,

            -- Media Buy
            google_cm360__ad.media_buy_id,

            -- Creative
            google_cm360__ad.creative_id,

            -- Site
            CAST(google_cm360__ad.site_id AS STRING) AS site_id,

            -- Device
            google_cm360__ad.device_id,

            -- Currency
            google_cm360__ad.currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            google_cm360__ad.impressions,
            google_cm360__ad.impressions_viewable,
            google_cm360__ad.impressions_measurable,
            google_cm360__ad.impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            google_cm360__ad.clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            google_cm360__ad.impressions_booked,
            google_cm360__ad.clicks_booked,
            google_cm360__ad.costs_booked,
            google_cm360__ad.impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            google_cm360__ad.video_completions_25_perc,
            google_cm360__ad.video_completions_50_perc,
            google_cm360__ad.video_completions_75_perc,
            google_cm360__ad.video_completions,
            google_cm360__ad.video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            google_cm360__ad.video_plays AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            google_cm360__ad.costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            google_cm360__ad.revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            google_cm360__ad.conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            google_cm360__ad.insertion_timestamp

        FROM {{ ref("fct_google_cm360__ad") }} AS google_cm360__ad

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google CM360'

        LEFT JOIN {{ ref("dim_google_cm360__site") }} AS cm360_site_names
            ON google_cm360__ad.site_id = cm360_site_names.site_id

    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Currency
            currency,

            -- Exchange
            exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            SUM(impressions_viewable) AS impressions_viewable,
            SUM(impressions_measurable) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            SUM(engagements) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            SUM(video_starts) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            SUM(media_cost) AS media_cost,
            SUM(revenue) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_google_dv360__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google DV360'

        WHERE
            1 = 1

        {{- dv360_youtube_trueview_exclusion() }}

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_xandr', false) %}
    xandr AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            SUM(viewable_impressions) AS impressions_viewable,
            SUM(view_measured_impressions) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            SUM(video_plays) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            SUM(revenue) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_xandr__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Xandr'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_gemius', false) %}
    gemius AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            {{ is_direct_buy_logic(medium = 'dim_platform.medium', site_name = 'gemius_site_names.site_name') }} AS is_direct_buy,

            -- Date
            event_date,

            -- Entity Hierarchy
            entity_hierarchy_id,

            -- Advertiser
            'N/A' AS advertiser_id,

            -- Campaign
            campaign_id,

            -- Media Buy
            media_buy_id,

            -- Creative
            creative_id,

            -- Site 
            fct_gemius__ad.site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            CAST(NULL AS STRING) AS currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,

            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            SUM(leads) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            CAST(NULL AS INTEGER) AS video_completions_25_perc,
            CAST(NULL AS INTEGER) AS video_completions_50_perc,
            CAST(NULL AS INTEGER) AS video_completions_75_perc,
            CAST(NULL AS INTEGER) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            CAST(NULL AS INTEGER) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            CAST(NULL AS NUMERIC) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            SUM(actions) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            SUM(interactions) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(fct_gemius__ad.insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_gemius__ad") }} AS fct_gemius__ad

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Gemius'

        LEFT JOIN {{ ref("dim_gemius__site") }} AS gemius_site_names
            ON fct_gemius__ad.site_id = gemius_site_names.site_id

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_google_dv360_youtube', false) %}
    google_dv360_youtube AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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
            video_id AS creative_id,

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            SUM(impressions_viewable) AS impressions_viewable,
            SUM(impressions_measurable) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            SUM(video_views) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            SUM(video_starts) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            SUM(post_impression_conversions) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_google_dv360_youtube__adgroup") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'YouTube DV360'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            site_id,

            -- Device
            device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,

            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked,
            CAST(NULL AS INTEGER) AS clicks_booked,
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            CAST(NULL AS INTEGER) AS video_completions_25_perc,
            CAST(NULL AS INTEGER) AS video_completions_50_perc,
            CAST(NULL AS INTEGER) AS video_completions_75_perc,
            CAST(NULL AS INTEGER) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            CAST(NULL AS INTEGER) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            SUM(post_impression_conversions) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_google_sa360__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Google SA360'
        WHERE
            1 = 1
            {{- sa360_site_exclusions(google_ads_table=google_ads_table, microsoft_ads_table=microsoft_ads_table) }}
        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_criteo', false) %}
    criteo AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            --Video Metrics
            CAST(NULL AS INTEGER) AS video_completions_25_perc,
            CAST(NULL AS INTEGER) AS video_completions_50_perc,
            CAST(NULL AS INTEGER) AS video_completions_75_perc,
            CAST(NULL AS INTEGER) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            CAST(NULL AS INTEGER) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("fct_criteo__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Criteo'

    ),
{% endif %}

{% if var('include_ttd', false) %}
    ttd AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            SUM(video_views) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            SUM(video_starts) AS video_starts,
            SUM(video_pauses) AS video_pauses,
            SUM(video_mutes) AS video_mutes,
            SUM(video_unmutes) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_ttd__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'The Trade Desk'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_twitter_ads', false) %}
    twitter_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            SUM(qualified_impressions) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            SUM(link_clicks) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            SUM(app_installs) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            SUM(app_clicks) AS app_clicks,
            SUM(engagements) AS engagements,
            SUM(billed_engagements) AS billed_engagements,
            SUM(media_engagements) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            SUM(leads) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            SUM(video_views) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            SUM(video_views_6_seconds) AS video_views_6_seconds,
            SUM(video_views_15_seconds) AS video_views_15_seconds,
            SUM(video_starts) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            SUM(social_follows) AS social_follows,
            SUM(social_replies) AS social_replies,
            SUM(social_retweets) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            SUM(social_post_likes) AS social_post_likes,
            SUM(social_post_shares) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_twitter_ads__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'X'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_flashtalking', false) %}
    flashtalking AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            {{ is_direct_buy_logic(medium = 'dim_platform.medium', site_name = 'flashtalking_site_names.site_name') }} AS is_direct_buy,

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

            -- Site
            flashtalking__ad.site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            CAST(NULL AS STRING) AS currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            SUM(frequency) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            SUM(impressions_booked) AS impressions_booked,
            CAST(NULL AS INTEGER)  AS clicks_booked,
            SUM(costs_booked) AS costs_booked,
            CAST(NULL AS INTEGER)  AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            SUM(video_starts) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(flashtalking__ad.insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_flashtalking__ad") }} as flashtalking__ad

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Flashtalking'
        LEFT JOIN {{ ref("dim_flashtalking__site") }} AS flashtalking_site_names
            ON flashtalking__ad.site_id = flashtalking_site_names.site_id

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_line_ads', false) %}
    line_ads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            SUM(video_completions_25_perc) AS video_completions_25_perc,
            SUM(video_completions_50_perc) AS video_completions_50_perc,
            SUM(video_completions_75_perc) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            CAST(NULL AS INTEGER) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            SUM(costs) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            SUM(conversions) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            SUM(purchases) AS purchases,
            SUM(cv_purchased) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_line_ads__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Line Ads'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

{% if var('include_teads', false) %}
    teads AS (

        SELECT

            -- Platform
            dim_platform.platform_id,
            dim_platform.platform,

            CAST(NULL AS BOOLEAN) AS is_direct_buy,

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

            -- Site
            'N/A' AS site_id,

            -- Device
            'N/A' AS device_id,

            -- Currency
            currency,

            -- Exchange
            'N/A' AS exchange_id,

            -- Platform Attributes
            'N/A' AS platform_attributes_id,

            -- Delivery Metrics
            SUM(impressions) AS impressions,
            SUM(impressions_viewable) AS impressions_viewable,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,
            
            -- Engagement Metrics
            SUM(clicks) AS clicks,
            CAST(NULL AS INTEGER) AS link_clicks,
            CAST(NULL AS INTEGER) AS inline_link_clicks,
            CAST(NULL AS INTEGER) AS outbound_clicks,
            CAST(NULL AS INTEGER) AS action_clicks,
            CAST(NULL AS INTEGER) AS display_time,
            CAST(NULL AS INTEGER) AS app_installs,
            CAST(NULL AS INTEGER) AS paid_saves,
            CAST(NULL AS INTEGER) AS earned_saves,
            CAST(NULL AS INTEGER) AS earned_clicks,
            CAST(NULL AS INTEGER) AS app_clicks,
            CAST(NULL AS INTEGER) AS engagements,
            CAST(NULL AS INTEGER) AS billed_engagements,
            CAST(NULL AS INTEGER) AS media_engagements,
            CAST(NULL AS INTEGER) AS engagements_viral,
            CAST(NULL AS INTEGER) AS redeems,
            CAST(NULL AS INTEGER) AS registrations,
            CAST(NULL AS INTEGER) AS segment_add_to_cart,
            CAST(NULL AS INTEGER) AS segment_purchase,
            CAST(NULL AS INTEGER) AS segment_view_content,
            CAST(NULL AS INTEGER) AS segment_omni_purchase,
            CAST(NULL AS INTEGER) AS segment_omni_add_to_cart,
            CAST(NULL AS INTEGER) AS impressions_booked, 
            CAST(NULL AS INTEGER) AS clicks_booked, 
            CAST(NULL AS INTEGER) AS costs_booked,
            CAST(NULL AS INTEGER) AS impressions_viewable_booked,
            CAST(NULL AS INTEGER) AS gmail_clicks_to_website,
            CAST(NULL AS INTEGER) AS gmail_forwards,
            CAST(NULL AS INTEGER) AS gmail_saves,
            CAST(NULL AS INTEGER) AS leads,
            CAST(NULL AS INTEGER) AS lead_form_opens,
            CAST(NULL AS INTEGER) AS form_submissions_website,
            CAST(NULL AS INTEGER) AS form_submissions_tiktok,
            CAST(NULL AS INTEGER) AS form_submissions_offline,
            CAST(NULL AS INTEGER) AS lead_generation_mail_contact_info_shares,
            CAST(NULL AS INTEGER) AS landing_page_views,
            CAST(NULL AS INTEGER) AS conversion_quantity_from_page_visit_clicks,

            -- Video Metrics
            CAST(NULL AS INTEGER) AS video_completions_25_perc,
            CAST(NULL AS INTEGER) AS video_completions_50_perc,
            CAST(NULL AS INTEGER) AS video_completions_75_perc,
            SUM(video_completions) AS video_completions,
            CAST(NULL AS INTEGER) AS video_views,
            CAST(NULL AS INTEGER) AS video_views_2_seconds,
            CAST(NULL AS INTEGER) AS video_views_6_seconds,
            CAST(NULL AS INTEGER) AS video_views_15_seconds,
            SUM(video_starts) AS video_starts,
            CAST(NULL AS INTEGER) AS video_pauses,
            CAST(NULL AS INTEGER) AS video_mutes,
            CAST(NULL AS INTEGER) AS video_unmutes,
            CAST(NULL AS NUMERIC) AS average_video_duration,
            CAST(NULL AS INTEGER) AS full_screen_video_plays,
            CAST(NULL AS INTEGER) AS video_thruplay,

            -- Audio Metrics
            CAST(NULL AS INTEGER) AS audio_views,

            -- Social Metrics
            CAST(NULL AS INTEGER) AS social_follows,
            CAST(NULL AS INTEGER) AS social_replies,
            CAST(NULL AS INTEGER) AS social_retweets,
            CAST(NULL AS INTEGER) AS social_post_comments,
            CAST(NULL AS INTEGER) AS social_post_likes,
            CAST(NULL AS INTEGER) AS social_post_shares,
            CAST(NULL AS INTEGER) AS social_post_reactions,
            CAST(NULL AS INTEGER) AS social_page_likes,

            -- Cost Metrics
            CAST(NULL AS NUMERIC) AS costs,
            CAST(NULL AS NUMERIC) AS media_cost,
            CAST(NULL AS NUMERIC) AS revenue,
            CAST(NULL AS NUMERIC) AS cost_per_app_install,
            CAST(NULL AS NUMERIC) AS cost_per_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_at_least_95percent_completed_video_view,
            CAST(NULL AS NUMERIC) AS cost_per_2second_50percent_viewability_video_view,
            CAST(NULL AS NUMERIC) AS inapp_app_install_cost_per_action,
            CAST(NULL AS NUMERIC) AS pinterest_checkout_cost_per_action,
            CAST(NULL AS NUMERIC) AS cpm_in_dollar,
            CAST(NULL AS NUMERIC) AS cpm_in_micro_dollar,
            CAST(NULL AS NUMERIC) AS costs_in_dollar,

            -- Conversion Metrics
            CAST(NULL AS NUMERIC) AS conversions,
            CAST(NULL AS NUMERIC) AS conversions_value,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS NUMERIC) AS purchases,
            CAST(NULL AS NUMERIC) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views,

            -- Metadata
            MAX(insertion_timestamp) AS insertion_timestamp

        FROM {{ ref("fct_teads__ad") }}

        INNER JOIN dim_platform
            ON dim_platform.platform = 'Teads'

        {{ dbt_measure_utils.group_by (n = 14) }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

filtered_nonzero_metrics AS (
    SELECT * FROM unioned
    WHERE {{ filter_if_all_null_or_zero([
        'impressions',
        'impressions_viewable',
        'impressions_measurable',
        'impressions_analyzed',
        'frequency',
        'earned_impressions',
        'qualified_impressions',
        'clicks',
        'link_clicks',
        'inline_link_clicks',
        'outbound_clicks',
        'action_clicks',
        'display_time',
        'app_installs',
        'paid_saves',
        'earned_saves',
        'earned_clicks',
        'app_clicks',
        'engagements',
        'billed_engagements',
        'media_engagements',
        'engagements_viral',
        'redeems',
        'registrations',
        'segment_add_to_cart',
        'segment_purchase',
        'segment_view_content',
        'segment_omni_purchase',
        'segment_omni_add_to_cart',
        'impressions_booked',
        'clicks_booked',
        'costs_booked',
        'impressions_viewable_booked',
        'gmail_clicks_to_website',
        'gmail_forwards',
        'gmail_saves',
        'leads',
        'lead_form_opens',
        'form_submissions_website',
        'form_submissions_tiktok',
        'form_submissions_offline',
        'lead_generation_mail_contact_info_shares',
        'landing_page_views',
        'conversion_quantity_from_page_visit_clicks',
        'video_completions_25_perc',
        'video_completions_50_perc',
        'video_completions_75_perc',
        'video_completions',
        'video_views',
        'video_views_2_seconds',
        'video_views_6_seconds',
        'video_views_15_seconds',
        'video_starts',
        'video_pauses',
        'video_mutes',
        'video_unmutes',
        'average_video_duration',
        'full_screen_video_plays',
        'video_thruplay',
        'audio_views',
        'social_follows',
        'social_replies',
        'social_retweets',
        'social_post_comments',
        'social_post_likes',
        'social_post_shares',
        'social_post_reactions',
        'social_page_likes',
        'costs',
        'media_cost',
        'revenue',
        'cost_per_app_install',
        'cost_per_completed_video_view',
        'cost_per_at_least_95percent_completed_video_view',
        'cost_per_2second_50percent_viewability_video_view',
        'inapp_app_install_cost_per_action',
        'pinterest_checkout_cost_per_action',
        'cpm_in_dollar',
        'cpm_in_micro_dollar',
        'costs_in_dollar',
        'conversions',
        'conversions_value',
        'actions',
        'post_impression_conversions',
        'purchases',
        'cv_purchased',
        'interactions',
        'store_visits',
        'visits',
        'result',
        'engaged_views'
    ]) }}
),

add_fx_metrics AS (
        SELECT

        -- Platform
        fct.platform_id,
        fct.platform,

        fct.is_direct_buy,

        -- Date
        fct.event_date,

        -- Advertiser
        fct.advertiser_id,

        -- Entity Hierarchy
        fct.entity_hierarchy_id,

        -- Campaign
        fct.campaign_id,

        -- Media Buy
        fct.media_buy_id,

        -- Creative
        fct.creative_id,

        -- Site
        fct.site_id,

        -- Device
        fct.device_id,

        -- Exchange
        fct.exchange_id,

        -- Platform Attributes
        fct.platform_attributes_id,

        -- Currency & Financial Metrics
        fct.currency AS currency_local,
        dim_fx.target_currency AS currency_base,

        fct.costs AS costs_local,
        SAFE_DIVIDE(fct.costs, dim_fx.exchange_rate) AS costs_base,

        fct.media_cost AS media_cost_local,
        SAFE_DIVIDE(fct.media_cost, dim_fx.exchange_rate) AS media_cost_base,

        fct.revenue AS revenue_local,
        SAFE_DIVIDE(fct.revenue, dim_fx.exchange_rate) AS revenue_base,

        fct.cost_per_app_install,
        fct.cost_per_completed_video_view,
        fct.cost_per_at_least_95percent_completed_video_view,
        fct.cost_per_2second_50percent_viewability_video_view,
        fct.inapp_app_install_cost_per_action,
        fct.pinterest_checkout_cost_per_action,
        
        fct.cpm_in_dollar,
        fct.cpm_in_micro_dollar,
        fct.costs_in_dollar,

        -- Delivery Metrics
        fct.impressions,
        fct.impressions_viewable,
        fct.impressions_measurable,
        fct.impressions_analyzed,
        fct.frequency,
        fct.earned_impressions,
        fct.qualified_impressions,

        -- Engagement Metrics
        fct.clicks,
        fct.link_clicks,
        fct.inline_link_clicks,
        fct.outbound_clicks,
        fct.action_clicks,
        fct.display_time,
        fct.app_installs,
        fct.paid_saves,
        fct.earned_saves,
        fct.earned_clicks,
        fct.app_clicks,
        fct.engagements,
        fct.billed_engagements,
        fct.media_engagements,
        fct.engagements_viral,
        fct.redeems,
        fct.registrations,
        fct.segment_add_to_cart,
        fct.segment_purchase,
        fct.segment_view_content,
        fct.segment_omni_purchase,
        fct.segment_omni_add_to_cart,
        fct.impressions_booked,
        fct.clicks_booked,
        fct.costs_booked AS costs_booked_local,
        SAFE_DIVIDE(fct.costs_booked, dim_fx.exchange_rate) AS costs_booked_base,
        fct.impressions_viewable_booked,
        fct.gmail_clicks_to_website,
        fct.gmail_forwards,
        fct.gmail_saves,
        fct.leads,
        fct.lead_form_opens,
        fct.form_submissions_website,
        fct.form_submissions_tiktok,
        fct.form_submissions_offline,
        fct.lead_generation_mail_contact_info_shares,
        fct.landing_page_views,
        fct.conversion_quantity_from_page_visit_clicks,

        -- Video Metrics
        fct.video_completions_25_perc,
        fct.video_completions_50_perc,
        fct.video_completions_75_perc,
        fct.video_completions,
        fct.video_views,
        fct.video_views_2_seconds,
        fct.video_views_6_seconds,
        fct.video_views_15_seconds,
        fct.video_starts,
        fct.video_pauses,
        fct.video_mutes,
        fct.video_unmutes,
        fct.average_video_duration,
        fct.full_screen_video_plays,
        fct.video_thruplay,
        fct.audio_views,

        -- Social Metrics
        fct.social_follows,
        fct.social_replies,
        fct.social_retweets,
        fct.social_post_comments,
        fct.social_post_likes,
        fct.social_post_shares,
        fct.social_post_reactions,
        fct.social_page_likes,

        -- Conversion Metrics
        fct.conversions,
        fct.conversions_value AS conversions_value_local,
        SAFE_DIVIDE(fct.conversions_value, dim_fx.exchange_rate) AS conversions_value_base,

        fct.actions,

        fct.post_impression_conversions,
        fct.purchases,
        fct.cv_purchased,
        fct.interactions,
        fct.store_visits,
        fct.visits,
        fct.result,
        fct.engaged_views,

        -- Metadata
        fct.insertion_timestamp

    FROM filtered_nonzero_metrics fct

    LEFT JOIN {{ ref('dim_exchange_rate') }} AS dim_fx
        ON
            dim_fx.target_currency = '{{ var('base_currency', 'USD') }}'
            AND fct.currency = dim_fx.source_currency
            AND fct.event_date >= dim_fx.valid_from
            AND fct.event_date < dim_fx.valid_to
),

add_platform_css_join_id AS (
    SELECT
        CASE
            WHEN platform IN ('Google Ads') AND creative_id = 'PMAX Campaign-Google Cross-network-Default Ad' THEN campaign_id
            WHEN platform IN ('Google DV360', 'Google Ads', 'Amazon DSP', 'The Trade Desk') THEN media_buy_id || '|' || creative_id
            WHEN platform IN ('Google CM360', 'Xandr', 'Adform', 'X', 'YouTube DV360') THEN media_buy_id
            WHEN platform IN ('Google SA360') THEN campaign_id
            -- TODO: Define mapping for Adjust, Apple Search Ads, Criteo, Flashtalking, YouTube Google Ads, Line Ads, Microsoft Ads, Pinterest
            ELSE creative_id  -- Explicit mapping for: Meta Ads, LinkedIn, Snapchat, TikTok. Fallback for others.
        END AS platform_css_join_id,
        * EXCEPT (platform)
    FROM add_fx_metrics
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'platform_id',
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'site_id',
        'device_id',
        'currency_local',
        'exchange_id',
        'platform_attributes_id'
    ]) }} AS unique_identifier_key,
    *
FROM add_platform_css_join_id
