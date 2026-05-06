{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["staging", "pinterest"],
        schema = 'staging',
        enabled = var('include_pinterest', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_pinterest', 'raw_pinterest_pin-promotion_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(ad_account_id AS STRING) AS advertiser_id,
        CAST(ad_account_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(campaign_objective_type AS STRING) AS campaign_category,
        CAST(campaign_status AS STRING) AS campaign_status,
        CAST(campaign_lifetime_spend_cap AS NUMERIC) AS campaign_budget,
        CAST(CAST(campaign_end_time AS TIMESTAMP) AS DATE) AS campaign_end_date,
        CAST(CAST(campaign_created_time AS TIMESTAMP) AS DATE) AS campaign_created_date,
        CAST(CAST(campaign_start_time AS TIMESTAMP) AS DATE) AS campaign_start_date,
        CAST(campaign_type AS STRING) AS campaign_type,

        -- Media Buy
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group_name AS STRING) AS media_buy_name,
        CAST(ad_group_billable_event AS STRING) AS media_buy_billing_event,
        CAST(ad_group_status AS STRING) AS media_buy_status,
        CAST(ad_group_targeting_spec AS STRING) AS ad_group_targeting_spec,
        CAST(ad_group_budget_type AS STRING) AS media_buy_budget_type,
        CAST(ad_group_type AS STRING) AS media_buy_type,
        CAST(CAST(ad_group_start_time AS TIMESTAMP) AS DATE) AS media_buy_start_date,
        CAST(CAST(ad_group_end_time AS TIMESTAMP) AS DATE) AS media_buy_end_date,

        -- Creative
        CAST(pin_promotion_id AS STRING) AS creative_id,
        CAST(pin_promotion_name AS STRING) AS creative_name,
        CAST(pin_promotion_creative_type AS STRING) AS creative_type,
        CAST(pin_promotion_destination_url AS STRING) AS creative_click_url,
        CAST(pin_promotion_status AS STRING) AS creative_status,

        -- Finance
        CAST(ad_account_currency AS STRING) AS currency,
        COALESCE(CAST(spend_in_account_currency_micro AS NUMERIC), 0) AS costs,
        COALESCE(CAST(spend_in_dollar AS NUMERIC), 0) AS costs_in_dollar,
        COALESCE(CAST(total_conversion_value_micro AS NUMERIC), 0) AS revenue,

        -- Delivery Metrics
        COALESCE(CAST(paid_saves AS INTEGER), 0) AS paid_saves,
        COALESCE(CAST(earned_saves AS INTEGER), 0) AS earned_saves,
        COALESCE(CAST(outbound_clicks AS INTEGER), 0) AS link_clicks,
        COALESCE(CAST(outbound_clicks AS INTEGER), 0) AS outbound_clicks,
        COALESCE(CAST(paid_clicks AS INTEGER), 0) AS paid_clicks,
        COALESCE(CAST(earned_clicks AS INTEGER), 0) AS earned_clicks,
        COALESCE(CAST(paid_impressions AS INTEGER), 0) AS paid_impressions,
        COALESCE(CAST(paid_impression AS INTEGER), 0) AS paid_impression,
        COALESCE(CAST(earned_impressions AS INTEGER), 0) AS earned_impressions,
        COALESCE(CAST(engagements AS INTEGER), 0) AS engagements,
        COALESCE(CAST(conversions__lead_ AS INTEGER), 0) AS leads,
        COALESCE(CAST(total_page_visit AS INTEGER), 0) AS landing_page_views,
        COALESCE(
            CAST(conversion_quantity_from_page_visit_clicks AS INTEGER), 0
        ) AS conversion_quantity_from_page_visit_clicks,
        COALESCE(CAST(total_inapp_app_install AS INTEGER), 0) AS total_inapp_app_install,
        COALESCE(CAST(cpm_in_dollar AS NUMERIC), 0) AS cpm_in_dollar,
        COALESCE(CAST(cpm_in_micro_dollar AS NUMERIC), 0) AS cpm_in_micro_dollar,
        COALESCE(
            CAST(cost_per_2second_50__viewability_video_view_micro AS NUMERIC), 0
        ) AS cost_per_2second_50percent_viewability_video_view,
        COALESCE(
            CAST(cost_per_at_least_95__completed_video_view_micro AS NUMERIC), 0
        ) AS cost_per_at_least_95percent_completed_video_view,
        COALESCE(
            CAST(cost_per_completed_video_view_micro AS NUMERIC), 0
        ) AS cost_per_completed_video_view,
        COALESCE(
            CAST(inapp_app_install_cost_per_action AS NUMERIC), 0
        ) AS inapp_app_install_cost_per_action,
        COALESCE(
            CAST(pinterest_checkout_cost_per_action AS NUMERIC), 0
        ) AS pinterest_checkout_cost_per_action,


        -- Conversion Measures
        COALESCE(CAST(conversions AS INTEGER), 0) AS conversions,
        COALESCE(CAST(clickthrough_conversions__checkout_ AS INTEGER), 0) AS post_click_checkout_conversions,
        COALESCE(CAST(clickthrough_conversions__add_to_cart_ AS INTEGER), 0) AS post_click_add_to_cart_conversions,
        COALESCE(CAST(clickthrough_conversions__page_visit_ AS INTEGER), 0) AS post_click_page_visit_conversions,
        COALESCE(CAST(clickthrough_conversions__custom_ AS INTEGER), 0) AS post_click_custom_conversions,

        COALESCE(CAST(viewthrough_conversions__checkout_ AS INTEGER), 0) AS post_impression_checkout_conversions,
        COALESCE(CAST(viewthrough_conversions__add_to_cart_ AS INTEGER), 0) AS post_impression_add_to_cart_conversions,
        COALESCE(CAST(viewthrough_conversions__page_visit_ AS INTEGER), 0) AS post_impression_page_visit_conversions,
        COALESCE(CAST(viewthrough_conversions__custom_ AS INTEGER), 0) AS post_impression_custom_conversions,

        COALESCE(CAST(checkout_value_from_click_conversions_micro AS NUMERIC), 0) AS post_click_checkout_revenue,
        COALESCE(CAST(clickthrough_value_micro__add_to_cart_ AS NUMERIC), 0) AS post_click_add_to_cart_revenue,
        COALESCE(CAST(clickthrough_value_micro__page_visit_ AS NUMERIC), 0) AS post_click_page_visit_revenue,
        COALESCE(CAST(clickthrough_value_micro__custom_ AS NUMERIC), 0) AS post_click_custom_revenue,

        COALESCE(CAST(checkout_value_from_view_conversions_micro AS NUMERIC), 0) AS post_impression_checkout_revenue,
        COALESCE(CAST(viewthrough_value_micro__add_to_cart_ AS NUMERIC), 0) AS post_impression_add_to_cart_revenue,
        COALESCE(CAST(viewthrough_value_micro__page_visit_ AS NUMERIC), 0) AS post_impression_page_visit_revenue,
        COALESCE(CAST(viewthrough_value_micro__custom_ AS NUMERIC), 0) AS post_impression_custom_revenue,

        -- Video Metrics
        COALESCE(CAST(paid_video_watched_at_25_ AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(paid_video_watched_at_50_ AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(paid_video_watched_at_75_ AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(paid_video_watched_at_100_ AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(paid_video_views AS INTEGER), 0) AS video_views,
        COALESCE(CAST(video_length AS NUMERIC), 0) AS video_length,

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
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
