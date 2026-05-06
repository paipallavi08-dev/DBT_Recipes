{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "snapchat"],
        enabled = var('include_snapchat', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_snapchat', 'raw_snapchat_ad-performance_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(ad_account_id AS STRING) AS advertiser_id,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,

        -- Media Buy
        CAST(ad_squad_id AS STRING) AS media_buy_id,

        -- Creative
        CAST(ad_id AS STRING) AS creative_id,

        -- Currency
        CAST(ad_account_currency AS STRING) AS currency,

        -- Conversions
        COALESCE(CAST(conversion_ad_view AS INTEGER), 0) AS conversion_ad_view,
        COALESCE(CAST(conversion_ad_view_view AS INTEGER), 0) AS conversion_ad_view_view,
        COALESCE(CAST(conversion_ad_view_swipe_up AS INTEGER), 0) AS conversion_ad_view_swipe_up,

        COALESCE(CAST(conversion_add_billing AS INTEGER), 0) AS conversion_add_billing,
        COALESCE(CAST(conversion_add_billing_view AS INTEGER), 0) AS conversion_add_billing_view,
        COALESCE(CAST(conversion_add_billing_swipe_up AS INTEGER), 0) AS conversion_add_billing_swipe_up,

        COALESCE(CAST(conversion_add_cart AS INTEGER), 0) AS conversion_add_cart,
        COALESCE(CAST(conversion_add_cart_view AS INTEGER), 0) AS conversion_add_cart_view,
        COALESCE(CAST(conversion_add_cart_swipe_up AS INTEGER), 0) AS conversion_add_cart_swipe_up,

        COALESCE(CAST(conversion_add_to_wishlist AS INTEGER), 0) AS conversion_add_to_wishlist,
        COALESCE(CAST(conversion_add_to_wishlist_view AS INTEGER), 0) AS conversion_add_to_wishlist_view,
        COALESCE(CAST(conversion_add_to_wishlist_swipe_up AS INTEGER), 0) AS conversion_add_to_wishlist_swipe_up,

        COALESCE(CAST(conversion_page_views AS INTEGER), 0) AS conversion_page_views,
        COALESCE(CAST(conversion_page_views_view AS INTEGER), 0) AS conversion_page_views_view,
        COALESCE(CAST(conversion_page_views_swipe_up AS INTEGER), 0) AS conversion_page_views_swipe_up,

        COALESCE(CAST(conversion_purchases_value AS NUMERIC), 0) AS conversion_purchases_value,
        COALESCE(CAST(conversion_purchases_value_view AS INTEGER), 0) AS conversion_purchases_value_view,
        COALESCE(CAST(conversion_purchases_value_swipe_up AS INTEGER), 0) AS conversion_purchases_value_swipe_up,

        COALESCE(CAST(conversion_purchases AS INTEGER), 0) AS conversion_purchases,
        COALESCE(CAST(conversion_purchases_view AS INTEGER), 0) AS conversion_purchases_view,
        COALESCE(CAST(conversion_purchases_swipe_up AS INTEGER), 0) AS conversion_purchases_swipe_up,

        COALESCE(CAST(conversion_save AS INTEGER), 0) AS conversion_save,
        COALESCE(CAST(conversion_save_view AS INTEGER), 0) AS conversion_save_view,
        COALESCE(CAST(conversion_save_swipe_up AS INTEGER), 0) AS conversion_save_swipe_up,

        COALESCE(CAST(conversion_searches AS INTEGER), 0) AS conversion_searches,
        COALESCE(CAST(conversion_searches_view AS INTEGER), 0) AS conversion_searches_view,
        COALESCE(CAST(conversion_searches_swipe_up AS INTEGER), 0) AS conversion_searches_swipe_up,

        COALESCE(CAST(conversion_share AS INTEGER), 0) AS conversion_share,
        COALESCE(CAST(conversion_share_view AS INTEGER), 0) AS conversion_share_view,
        COALESCE(CAST(conversion_share_swipe_up AS INTEGER), 0) AS conversion_share_swipe_up,

        COALESCE(CAST(conversion_sign_ups AS INTEGER), 0) AS conversion_sign_ups,
        COALESCE(CAST(conversion_sign_ups_view AS INTEGER), 0) AS conversion_sign_ups_view,
        COALESCE(CAST(conversion_sign_ups_swipe_up AS INTEGER), 0) AS conversion_sign_ups_swipe_up,

        COALESCE(CAST(conversion_start_checkout AS INTEGER), 0) AS conversion_start_checkout,
        COALESCE(CAST(conversion_start_checkout_view AS INTEGER), 0) AS conversion_start_checkout_view,
        COALESCE(CAST(conversion_start_checkout_swipe_up AS INTEGER), 0) AS conversion_start_checkout_swipe_up,

        COALESCE(CAST(conversion_subscribe AS INTEGER), 0) AS conversion_subscribe,
        COALESCE(CAST(conversion_subscribe_view AS INTEGER), 0) AS conversion_subscribe_view,
        COALESCE(CAST(conversion_subscribe_swipe_up AS INTEGER), 0) AS conversion_subscribe_swipe_up,

        COALESCE(CAST(conversion_view_content AS INTEGER), 0) AS conversion_view_content,
        COALESCE(CAST(conversion_view_content_view AS INTEGER), 0) AS conversion_view_content_view,
        COALESCE(CAST(conversion_view_content_swipe_up AS INTEGER), 0) AS conversion_view_content_swipe_up,

        COALESCE(CAST(custom_event_1 AS INTEGER), 0) AS conversion_custom_event_1,
        COALESCE(CAST(custom_event_1_view AS INTEGER), 0) AS conversion_custom_event_1_view,
        COALESCE(CAST(custom_event_1_swipe_up AS INTEGER), 0) AS conversion_custom_event_1_swipe_up,

        COALESCE(CAST(custom_event_2 AS INTEGER), 0) AS conversion_custom_event_2,
        COALESCE(CAST(custom_event_2_view AS INTEGER), 0) AS conversion_custom_event_2_view,
        COALESCE(CAST(custom_event_2_swipe_up AS INTEGER), 0) AS conversion_custom_event_2_swipe_up,

        COALESCE(CAST(custom_event_3 AS INTEGER), 0) AS conversion_custom_event_3,
        COALESCE(CAST(custom_event_3_view AS INTEGER), 0) AS conversion_custom_event_3_view,
        COALESCE(CAST(custom_event_3_swipe_up AS INTEGER), 0) AS conversion_custom_event_3_swipe_up,

        COALESCE(CAST(custom_event_4 AS INTEGER), 0) AS conversion_custom_event_4,
        COALESCE(CAST(custom_event_4_view AS INTEGER), 0) AS conversion_custom_event_4_view,
        COALESCE(CAST(custom_event_4_swipe_up AS INTEGER), 0) AS conversion_custom_event_4_swipe_up,

        COALESCE(CAST(custom_event_5 AS INTEGER), 0) AS conversion_custom_event_5,
        COALESCE(CAST(custom_event_5_view AS INTEGER), 0) AS conversion_custom_event_5_view,
        COALESCE(CAST(custom_event_5_swipe_up AS INTEGER), 0) AS conversion_custom_event_5_swipe_up,

        -- Measures
        COALESCE(CAST(total_installs AS INTEGER), 0) AS app_installs,
        COALESCE(CAST(swipes AS INTEGER), 0) AS clicks,
        COALESCE(CAST(native_leads AS NUMERIC), 0) AS leads,
        COALESCE(CAST(spend AS NUMERIC), 0) AS costs,
        COALESCE(CAST(shares AS INTEGER), 0) AS shares,
        COALESCE(CAST(frequency AS NUMERIC), 0) AS frequency,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(earned_impressions AS INTEGER), 0) AS earned_impressions,
        COALESCE(CAST(measured_impressions AS INTEGER), 0) AS impressions_measurable,
        COALESCE(CAST(viewable_impressions AS INTEGER), 0) AS impressions_viewable,
        COALESCE(CAST(screen_time_millis AS INTEGER), 0) AS display_time,
        COALESCE(CAST(quartile_1 AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(quartile_2 AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(quartile_3 AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(view_completion AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(video_views AS INTEGER), 0) AS video_views,
        COALESCE(CAST(video_views_15s AS INTEGER), 0) AS video_views_15_seconds,
        COALESCE(CAST(landing_page_views AS INTEGER), 0) AS landing_page_views,
        COALESCE(CAST(conversion_visit AS INTEGER), 0) AS visits,

        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'currency'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
