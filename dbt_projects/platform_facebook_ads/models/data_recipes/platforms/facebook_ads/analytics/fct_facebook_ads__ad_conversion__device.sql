{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "facebook_ads"],
        enabled = var('include_facebook_ads', false)
    )
}}

WITH dwh_facebook_ads__ad_conversion__device AS (
    SELECT * FROM {{ ref('dwh_facebook_ads__ad_conversion__device') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

aggregated_facebook_ads__ad__placement_device AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        conversion_id,
        device_id,
        platform_attributes_id,
        currency,
        SUM(impressions) AS impressions,
        SUM(social_clicks) AS social_clicks,
        SUM(inline_link_clicks) AS inline_link_clicks,
        SUM(outbound_clicks) AS outbound_clicks,
        SUM(costs) AS costs,
        SUM(media_buy_booked_cost) AS media_buy_booked_cost,
        SUM(estimated_ad_recall_rate) AS estimated_ad_recall_rate,
        SUM(estimated_ad_recallers) AS estimated_ad_recallers,
        SUM(video_plays) AS video_plays,
        SUM(views_15_seconds) AS views_15_seconds,
        SUM(views_30_seconds) AS views_30_seconds,
        SUM(video_views_2_seconds) AS video_views_2_seconds,
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_average_duration_seconds) AS video_average_duration_seconds,
        SUM(video_thruplay) AS video_thruplay,
        SUM(canvas_average_view_percent) AS canvas_average_view_percent,
        SUM(canvas_average_view_time) AS canvas_average_view_time,
        SUM(app_installs_1_day_click) AS app_installs_1_day_click,
        SUM(app_installs_7_day_click) AS app_installs_7_day_click,
        SUM(app_installs_28_day_click) AS app_installs_28_day_click,
        SUM(mobile_app_installs) AS mobile_app_installs,
        SUM(mobile_purchase) AS mobile_purchase,
        SUM(link_clicks) AS link_clicks,
        SUM(social_app_installs) AS social_app_installs,
        SUM(social_post_comments) AS social_post_comments,
        SUM(social_post_reactions) AS social_post_reactions,
        SUM(social_post_shares) AS social_post_shares,
        SUM(social_event_responses) AS social_event_responses,
        SUM(social_page_likes) AS social_page_likes,
        SUM(social_post_engagement) AS social_post_engagement,
        SUM(page_engagements) AS page_engagements,
        SUM(store_visits) AS store_visits,
        SUM(landing_page_views) AS landing_page_views,
        SUM(leads) AS leads,
        SUM(photo_views) AS photo_views,
        SUM(video_views) AS video_views,
        SUM(redeems) AS redeems,
        SUM(registrations) AS registrations,
        SUM(conversions) AS conversions,
        SUM(actions) AS actions,
        SUM(action_1_day_view) AS action_1_day_view,
        SUM(action_7_day_view) AS action_7_day_view,
        SUM(action_28_day_view) AS action_28_day_view,
        SUM(action_1_day_click) AS action_1_day_click,
        SUM(action_7_day_click) AS action_7_day_click,
        SUM(action_28_day_click) AS action_28_day_click,
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_click_conversions_7_days) AS post_click_conversions_7_days,
        SUM(post_click_conversions_28_days) AS post_click_conversions_28_days,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(post_impression_conversions_7_days) AS post_impression_conversions_7_days,
        SUM(post_impression_conversions_28_days) AS post_impression_conversions_28_days,
        SUM(segment_add_to_cart) AS segment_add_to_cart,
        SUM(segment_purchase) AS segment_purchase,
        SUM(segment_view_content) AS segment_view_content,
        SUM(segment_omni_purchase) AS segment_omni_purchase,
        SUM(segment_omni_add_to_cart) AS segment_omni_add_to_cart,
        SUM(segment_add_to_cart_value) AS segment_add_to_cart_value,
        SUM(segment_purchase_value) AS segment_purchase_value,
        SUM(segment_view_content_value) AS segment_view_content_value,
        SUM(segment_omni_purchase_value) AS segment_omni_purchase_value,
        SUM(segment_omni_add_to_cart_value) AS segment_omni_add_to_cart_value,
        SUM(revenue) AS revenue,
        MAX(insertion_timestamp) AS insertion_timestamp
    FROM dwh_facebook_ads__ad_conversion__device
    {{ dbt_measure_utils.group_by (n = 9) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'conversion_id',
            'device_id',
            'platform_attributes_id',
            'currency'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_facebook_ads__ad__placement_device
