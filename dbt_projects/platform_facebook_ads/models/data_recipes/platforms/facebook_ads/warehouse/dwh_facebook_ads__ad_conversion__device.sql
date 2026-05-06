{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "facebook_ads"],
        enabled = var('include_facebook_ads', false)
    )
}}

WITH stg_facebook_ads__ad_conversion__device AS (
    SELECT * FROM {{ ref('stg_facebook_ads__ad_conversion__device') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_facebook_ads__ad_conversion__device AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                conversion_id,
                action_attribution_window,
                device_id,
                platform_attributes_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_facebook_ads__ad_conversion__device
    QUALIFY row_num = 1
),

aggregated_facebook_ads__ad__placement_device AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        conversion_id,
        conversion_name,
        device_id,
        device_category,
        CONCAT(publisher_platform, '_', device_platform, '_', platform_position) AS strategy_id,
        CONCAT(device_platform, '_', platform_position) AS strategy_name,
        platform_attributes_id,
        publisher_platform,
        platform_position,
        device_platform,
        currency,
        SUM(impressions) AS impressions,
        SUM(social_clicks) AS social_clicks,
        SUM(inline_link_clicks) AS inline_link_clicks,
        SUM(outbound_clicks) AS outbound_clicks,
        SUM(costs) AS costs,
        SUM(media_buy_booked_cost) AS media_buy_booked_cost,
        SUM(estimated_ad_recall_rate) AS estimated_ad_recall_rate,
        SUM(estimated_ad_recallers) AS estimated_ad_recallers,
        SUM(CASE
            WHEN action_attribution_window = 'default'
                THEN video_plays
            ELSE 0
        END) AS video_plays,
        SUM(views_15_seconds) AS views_15_seconds,
        SUM(views_30_seconds) AS views_30_seconds,
        SUM(video_views_2_seconds) AS video_views_2_seconds,
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_average_duration_seconds) AS video_average_duration_seconds,
        SUM(CASE
            WHEN action_attribution_window = 'default'
                THEN video_thruplay
            ELSE 0
        END) AS video_thruplay,
        SUM(canvas_average_view_percent) AS canvas_average_view_percent,
        SUM(canvas_average_view_time) AS canvas_average_view_time,
        SUM(CASE
            WHEN action_attribution_window = '1d_click' AND action_type = 'mobile_app_install'
                THEN actions
            ELSE 0
        END) AS app_installs_1_day_click,
        SUM(CASE
            WHEN action_attribution_window = '7d_click' AND action_type = 'mobile_app_install'
                THEN actions
            ELSE 0
        END) AS app_installs_7_day_click,
        SUM(CASE
            WHEN action_attribution_window = '28d_click' AND action_type = 'mobile_app_install'
                THEN actions
            ELSE 0
        END) AS app_installs_28_day_click,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'mobile_app_install'
                THEN actions
            ELSE 0
        END) AS mobile_app_installs,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'purchase'
                THEN actions
            ELSE 0
        END) AS mobile_purchase,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'link_click'
                THEN actions
            ELSE 0
        END) AS link_clicks,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'omni_app_installs'
                THEN actions
            ELSE 0
        END) AS social_app_installs,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'comment'
                THEN actions
            ELSE 0
        END) AS social_post_comments,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'post_reaction'
                THEN actions
            ELSE 0
        END) AS social_post_reactions,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'post'
                THEN actions
            ELSE 0
        END) AS social_post_shares,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'rsvp'
                THEN actions
            ELSE 0
        END) AS social_event_responses,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'like'
                THEN actions
            ELSE 0
        END) AS social_page_likes,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'post_engagement'
                THEN actions
            ELSE 0
        END) AS social_post_engagement,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'page_engagement'
                THEN actions
            ELSE 0
        END) AS page_engagements,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'store_visit'
                THEN actions
            ELSE 0
        END) AS store_visits,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'landing_page_view'
                THEN actions
            ELSE 0
        END) AS landing_page_views,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'lead'
                THEN actions
            ELSE 0
        END) AS leads,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'photo_view'
                THEN actions
            ELSE 0
        END) AS photo_views,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'video_view'
                THEN actions
            ELSE 0
        END) AS video_views,
        SUM(CASE
            WHEN
                action_attribution_window = 'default'
                AND action_type = 'app_custom_event.fb_mobile_achievement_unlocked'
                THEN actions
            ELSE 0
        END) AS redeems,
        SUM(CASE
            WHEN
                action_attribution_window = 'default'
                AND action_type = 'app_custom_event.fb_mobile_complete_registration'
                THEN actions
            ELSE 0
        END)
        + SUM(CASE
            WHEN
                action_attribution_window = 'default'
                AND action_type = 'offsite_conversion.fb_pixel_complete_registration'
                THEN actions
            ELSE 0
        END) AS registrations,
        SUM(CASE
            WHEN action_attribution_window = 'default'
                THEN conversions
            ELSE 0
        END) AS conversions,
        SUM(CASE
            WHEN action_attribution_window = 'default'
                THEN actions
            ELSE 0
        END) AS actions,
        SUM(CASE WHEN action_attribution_window = '1d_view' THEN action_values ELSE 0 END) AS action_1_day_view,
        SUM(CASE WHEN action_attribution_window = '7d_view' THEN action_values ELSE 0 END) AS action_7_day_view,
        SUM(CASE WHEN action_attribution_window = '28d_view' THEN action_values ELSE 0 END) AS action_28_day_view,
        SUM(CASE WHEN action_attribution_window = '1d_click' THEN action_values ELSE 0 END) AS action_1_day_click,
        SUM(CASE WHEN action_attribution_window = '7d_click' THEN action_values ELSE 0 END) AS action_7_day_click,
        SUM(CASE WHEN action_attribution_window = '28d_click' THEN action_values ELSE 0 END) AS action_28_day_click,
        SUM(CASE
            WHEN action_attribution_window = '1d_click'
                THEN actions
            ELSE 0
        END) AS post_click_conversions,
        SUM(CASE
            WHEN action_attribution_window = '7d_click'
                THEN actions
            ELSE 0
        END) AS post_click_conversions_7_days,
        SUM(CASE
            WHEN action_attribution_window = '28d_click'
                THEN actions
            ELSE 0
        END) AS post_click_conversions_28_days,
        SUM(CASE
            WHEN action_attribution_window = '1d_view'
                THEN actions
            ELSE 0
        END) AS post_impression_conversions,
        SUM(CASE
            WHEN action_attribution_window = '7d_view'
                THEN actions
            ELSE 0
        END) AS post_impression_conversions_7_days,
        SUM(CASE
            WHEN action_attribution_window = '28d_view'
                THEN actions
            ELSE 0
        END) AS post_impression_conversions_28_days,
        SUM(
            CASE
                WHEN
                    action_attribution_window = 'default'
                    AND action_type = 'add_to_cart'
                    THEN catalog_segment_actions
                ELSE 0
            END
        ) AS segment_add_to_cart,
        SUM(
            CASE
                WHEN
                    action_attribution_window = 'default'
                    AND action_type = 'purchase'
                    THEN catalog_segment_actions
                ELSE 0
            END
        ) AS segment_purchase,
        SUM(
            CASE
                WHEN
                    action_attribution_window = 'default'
                    AND action_type = 'view_content'
                    THEN catalog_segment_actions
                ELSE 0
            END
        ) AS segment_view_content,
        SUM(
            CASE
                WHEN
                    action_attribution_window = 'default'
                    AND action_type = 'omni_purchase'
                    THEN catalog_segment_actions
                ELSE 0
            END
        ) AS segment_omni_purchase,
        SUM(
            CASE
                WHEN
                    action_attribution_window = 'default'
                    AND action_type = 'omni_add_to_cart'
                    THEN catalog_segment_actions
                ELSE 0
            END
        ) AS segment_omni_add_to_cart,
        SUM(
            CASE
                WHEN
                    action_attribution_window = 'default'
                    AND action_type = 'add_to_cart'
                    THEN catalog_segment_value
                ELSE 0
            END
        ) AS segment_add_to_cart_value,
        SUM(
            CASE
                WHEN
                    action_attribution_window = 'default'
                    AND action_type = 'purchase'
                    THEN catalog_segment_value
                ELSE 0
            END
        ) AS segment_purchase_value,
        SUM(
            CASE
                WHEN
                    action_attribution_window = 'default'
                    AND action_type = 'view_content'
                    THEN catalog_segment_value
                ELSE 0
            END
        ) AS segment_view_content_value,
        SUM(
            CASE
                WHEN
                    action_attribution_window = 'default'
                    AND action_type = 'omni_purchase'
                    THEN catalog_segment_value
                ELSE 0
            END
        ) AS segment_omni_purchase_value,
        SUM(
            CASE
                WHEN
                    action_attribution_window = 'default'
                    AND action_type = 'omni_add_to_cart'
                    THEN catalog_segment_value
                ELSE 0
            END
        ) AS segment_omni_add_to_cart_value,
        SUM(
            CASE
                WHEN
                    action_attribution_window = 'default'
                    THEN action_values
                ELSE 0
            END
        ) AS revenue,
        SUM(CASE
            WHEN action_attribution_window = 'default' AND action_type = 'lead'
                THEN actions
            ELSE 0
        END) AS lead,
        MAX(insertion_timestamp) AS insertion_timestamp
    FROM dedup_stg_facebook_ads__ad_conversion__device
    {{ dbt_measure_utils.group_by (n = 16) }}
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
    *
FROM aggregated_facebook_ads__ad__placement_device
