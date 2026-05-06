{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "twitter_ads"],
        enabled = var('include_twitter_ads', false) 
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_twitter_ads', 'raw_twitter-ads_promoted-tweets_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(account_id AS STRING) AS advertiser_id,
        CAST(account_name AS STRING) AS advertiser_name,
        CAST(account_id_ui AS STRING) AS advertiser_id_ui,
        CAST(account_timezone AS STRING) AS advertiser_timezone,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(objective AS STRING) AS campaign_category,
        CAST(campaign_entity_status AS STRING) AS campaign_entity_status,
        CAST(campaign_frequency_cap AS STRING) AS campaign_frequency_cap,
        CAST(campaign_total_budget_amount_local_micro AS INTEGER) AS campaign_budget,
        CAST(campaign_daily_budget_amount_local_micro AS INTEGER) AS campaign_daily_budget_amount_local_micro,
        CAST(funding_instrument_id AS STRING) AS campaign_billing_code,
        CAST(funding_instrument_description AS STRING) AS campaign_billing_description,

        -- Media Buy
        CAST(line_item_id AS STRING) AS media_buy_id,
        CAST(line_item_name AS STRING) AS media_buy_name,
        CAST(SAFE_CAST(line_item_start_time AS TIMESTAMP) AS DATE) AS media_buy_start_date,
        CAST(SAFE_CAST(line_item_end_time AS TIMESTAMP) AS DATE) AS media_buy_end_date,
        CAST(line_item_bid_strategy AS STRING) AS media_buy_bid_strategy,
        CAST(line_item_product_type AS STRING) AS media_buy_product_type,
        CAST(media_type AS STRING) AS media_buy_type,
        CAST(line_item_placements AS STRING) AS media_buy_section,
        CAST(line_item_goal AS STRING) AS media_buy_goal,
        CAST(line_item_tracking_tags AS STRING) AS media_buy_tracking_tags,
        CAST(line_item_total_budget_amount_local_micro AS NUMERIC) AS media_buy_budget,
        CAST(line_item_bid_amount_local_micro AS NUMERIC) AS media_buy_bid_amount_local_micro,

        -- Creative
        CAST(tweet_id AS STRING) AS creative_id,
        CAST(tweet_name AS STRING) AS creative_name,
        CAST(tweet AS STRING) AS creative_tweet,
        CAST(creative_type AS STRING) AS creative_type,
        SAFE_CAST(tweet_created_at AS TIMESTAMP) AS creative_created_at,
        CAST(media_category AS STRING) AS creative_category,

        -- Device, Placement & Currency
        CAST(placement AS STRING) AS placement,
        CAST(campaign_currency AS STRING) AS currency,

        -- Cost Metric
        COALESCE(CAST(costs AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(url_clicks AS INTEGER), 0) AS link_clicks,
        COALESCE(CAST(app_clicks AS INTEGER), 0) AS app_clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(qualified_impressions AS INTEGER), 0) AS qualified_impressions,
        COALESCE(CAST(engagements AS INTEGER), 0) AS engagements,
        COALESCE(CAST(billed_engagements AS INTEGER), 0) AS billed_engagements,
        COALESCE(CAST(media_engagements AS INTEGER), 0) AS media_engagements,
        COALESCE(CAST(card_engagements AS INTEGER), 0) AS leads,
        COALESCE(CAST(media_views AS INTEGER), 0) AS media_views,
        COALESCE(CAST(mobile_conversion_installs AS INTEGER), 0) AS app_installs,
        COALESCE(CAST(mobile_conversion_shares AS INTEGER), 0) AS social_post_shares,

        -- Social Metrics
        COALESCE(CAST(likes AS INTEGER), 0) AS social_post_likes,
        COALESCE(CAST(follows AS INTEGER), 0) AS social_follows,
        COALESCE(CAST(retweets AS INTEGER), 0) AS social_retweets,
        COALESCE(CAST(replies AS INTEGER), 0) AS social_replies,

        -- Video Metrics
        COALESCE(CAST(video_cta_clicks AS NUMERIC), 0) AS video_clicks,
        COALESCE(CAST(video_3s100pct_views AS NUMERIC), 0) AS video_views_3_seconds,
        COALESCE(CAST(video_6s_views AS NUMERIC), 0) AS video_views_6_seconds,
        COALESCE(CAST(video_15s_views AS NUMERIC), 0) AS video_views_15_seconds,
        COALESCE(CAST(video_views_25 AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(video_views_50 AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(video_views_75 AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(video_views_100 AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(video_total_views AS INTEGER), 0) AS video_views,
        COALESCE(CAST(video_content_starts AS INTEGER), 0) AS video_starts,

        -- Metadata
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
