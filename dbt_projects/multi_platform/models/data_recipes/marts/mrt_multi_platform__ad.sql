{{ dbt_measure_utils.standardised_materialisation_config(type = 'view') }}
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
    'google_cm360',
    'google_dv360',
    'google_dv360_youtube',
    'google_sa360',
    'line_ads',
    'linkedin',
    'microsoft_ads',
    'pinterest',
    'reddit',
    'ssi_standard',
    'sklik',
    'snapchat',
    'teads',
    'tiktok',
    'ttd',
    'twitter_ads',
    'xandr'
] %}
{% set delivery_platforms = platforms | reject('equalto', 'ssi_standard') | list %}
{% set is_enabled = check_any_platform_enabled(platforms) %}
{% set cte_list = [] %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform"] + platforms,
        enabled = is_enabled
    )
}}

WITH

{% if delivery_platforms | length > 0 %}
    delivery_data AS (

        SELECT

            -- Dimensions
            'Delivery' AS data_source,
            fct.is_direct_buy,
            fct.entity_hierarchy_id,
            fct.platform_css_join_id,
            fct.platform_id,
            dim_platform.platform,
            fct.event_date,
            fct.advertiser_id,
            fct.campaign_id,
            fct.media_buy_id,
            fct.creative_id,
            crt.creative_name,
            fct.site_id,
            fct.device_id,
            fct.exchange_id,
            fct.platform_attributes_id,
            fct.currency_local,
            fct.currency_base,
            dim_fx.exchange_rate AS exchange_rate_base,

            -- Platform budget attributes
            COALESCE(mby.media_buy_budget, cmp.campaign_budget) AS platform_budget_amount,
            CASE
              WHEN mby.media_buy_budget IS NOT NULL
                THEN COALESCE(mby.media_buy_start_date, cmp.campaign_start_date)
              ELSE
                cmp.campaign_start_date
            END AS platform_budget_start_date,
            CASE
              WHEN mby.media_buy_budget IS NOT NULL
                THEN COALESCE(mby.media_buy_end_date, cmp.campaign_end_date)
              ELSE
                cmp.campaign_end_date
            END AS platform_budget_end_date,
            CASE 
              WHEN mby.media_buy_budget IS NOT NULL
                THEN fct.media_buy_id
              ELSE
                fct.campaign_id
            END AS platform_budget_source_id,

            -- Delivery Metrics
            fct.impressions,
            fct.impressions_viewable,
            CAST(NULL AS INTEGER) AS groupm_billable_impressions,
            CAST(NULL AS INTEGER) AS groupm_measurable_impressions,
            CAST(NULL AS INTEGER) AS groupm_viewable_impressions,
            CAST(NULL AS INTEGER) AS total_impressions_analyzed,
            CAST(NULL AS INTEGER) AS filtered_impressions_analyzed,
            CAST(NULL AS INTEGER) AS valid_impressions,
            CAST(NULL AS INTEGER) AS buying_action_value,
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
            fct.costs_booked_local,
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

            --Video Metrics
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

            -- Audio Metrics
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

            -- Cost Metrics
            fct.costs_local,
            fct.media_cost_local,
            fct.revenue_local,
            fct.cost_per_app_install,
            fct.cost_per_completed_video_view,
            fct.cost_per_at_least_95percent_completed_video_view,
            fct.cost_per_2second_50percent_viewability_video_view,
            fct.inapp_app_install_cost_per_action,
            fct.pinterest_checkout_cost_per_action,
            fct.cpm_in_dollar,
            fct.cpm_in_micro_dollar,
            fct.costs_in_dollar,

            -- Conversion Metrics
            fct.conversions,
            fct.conversions_value_local,
            fct.actions,
            fct.post_impression_conversions,
            fct.purchases,
            fct.cv_purchased,
            fct.interactions,
            fct.store_visits,
            fct.visits,
            fct.result,
            fct.engaged_views

        FROM {{ ref('fct_multi_platform__ad') }} AS fct
            LEFT JOIN {{ ref('dim_multi_platform__campaign') }} AS cmp
                ON fct.campaign_id = cmp.campaign_id
            LEFT JOIN {{ ref('dim_multi_platform__media_buy') }} AS mby
                ON fct.media_buy_id = mby.media_buy_id
            LEFT JOIN {{ ref('dim_multi_platform__creative') }} AS crt
                ON fct.creative_id = crt.creative_id
            LEFT JOIN {{ ref('dim_multi_platform__platform') }} AS dim_platform
                ON fct.platform_id = dim_platform.platform_id
            LEFT JOIN {{ ref('dim_exchange_rate') }} AS dim_fx
                ON
                    dim_fx.target_currency = '{{ var('base_currency', 'USD') }}'
                    AND fct.currency_local = dim_fx.source_currency
                    AND fct.event_date >= dim_fx.valid_from
                    AND fct.event_date < dim_fx.valid_to
    ),

    {% do cte_list.append('delivery_data') %}

{% endif %}

{% if var('include_ssi_standard', false) %}
    ssi_standard AS (

        SELECT

            -- Dimensions
            'Site Serve' AS data_source,
            CAST(NULL AS BOOLEAN) AS is_direct_buy,
            ssi.entity_hierarchy_id,
            ssi.platform_css_join_id,
            ssi.platform_id,
            ssi.platform,
            ssi.event_date,
            ssi.advertiser_id,
            ssi.campaign_id,
            ssi.media_buy_id,
            ssi.creative_id,
            crt.creative_name,
            ssi.site_id,
            'N/A' AS device_id,
            'N/A' AS exchange_id,
            'N/A' AS platform_attributes_id,
            ssi.currency AS currency_local,
            dim_fx.target_currency AS currency_base,
            dim_fx.exchange_rate AS exchange_rate_base,

            -- Platform budget attributes
            CAST(NULL AS NUMERIC) AS platform_budget_amount,
            CAST(NULL AS DATE) AS platform_budget_start_date,
            CAST(NULL AS DATE) AS platform_budget_end_date,
            CAST(NULL AS STRING) AS platform_budget_source_id,

            -- Delivery Metrics
            ssi.impressions,
            CAST(NULL AS INTEGER) AS impressions_viewable,
            ssi.groupm_billable_impressions,
            ssi.groupm_measurable_impressions,
            ssi.groupm_viewable_impressions,
            ssi.total_impressions_analyzed,
            ssi.filtered_impressions_analyzed,
            ssi.valid_impressions,
            ssi.buying_action_value,
            CAST(NULL AS INTEGER) AS impressions_measurable,
            CAST(NULL AS INTEGER) AS impressions_analyzed,
            CAST(NULL AS INTEGER) AS frequency,
            CAST(NULL AS INTEGER) AS earned_impressions,
            CAST(NULL AS INTEGER) AS qualified_impressions,

            -- Engagement Metrics
            ssi.clicks,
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
            ssi.engagements,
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
            CAST(NULL AS INTEGER) AS costs_booked_local,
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
            ssi.video_completions_25_perc,
            ssi.video_completions_50_perc,
            ssi.video_completions_75_perc,
            ssi.video_completions,
            ssi.video_starts AS video_views,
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
            ssi.costs AS costs_local,
            CAST(NULL AS NUMERIC) AS media_cost_local,
            CAST(NULL AS NUMERIC) AS revenue_local,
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
            CAST(NULL AS NUMERIC) AS conversions_value_local,
            CAST(NULL AS INTEGER) AS actions,
            CAST(NULL AS NUMERIC) AS post_impression_conversions,
            CAST(NULL AS INTEGER) AS purchases,
            CAST(NULL AS INTEGER) AS cv_purchased,
            CAST(NULL AS INTEGER) AS interactions,
            CAST(NULL AS INTEGER) AS store_visits,
            CAST(NULL AS INTEGER) AS visits,
            CAST(NULL AS INTEGER) AS result,
            CAST(NULL AS INTEGER) AS engaged_views

        FROM {{ ref('fct_site_serve__standard__ad') }} AS ssi
        LEFT JOIN {{ ref('dim_multi_platform__creative') }} AS crt
            ON ssi.creative_id = crt.creative_id
        LEFT JOIN {{ ref('dim_exchange_rate') }} AS dim_fx
                ON
                    dim_fx.target_currency = '{{ var('base_currency', 'USD') }}'
                    AND ssi.currency = dim_fx.source_currency
                    AND ssi.event_date >= dim_fx.valid_from
                    AND ssi.event_date < dim_fx.valid_to
),

    {% do cte_list.append('ssi_standard') %}
{% endif %}

{% if cte_list | length > 0 %}
unioned AS (

    {{ union_ctes(ctes = cte_list) }}

)
{% endif %}

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'entity_hierarchy_id',
            'platform_id',
            'platform_css_join_id',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'site_id',
            'device_id',
            'exchange_id',
            'platform_attributes_id',
            'currency_local',
            'currency_base'
    ]) }} AS unique_identifier_key,
  *,
  CURRENT_TIMESTAMP() AS insertion_timestamp
FROM unioned
