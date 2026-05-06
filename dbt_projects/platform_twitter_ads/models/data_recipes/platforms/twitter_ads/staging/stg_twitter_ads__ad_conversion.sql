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
    FROM {{ source('raw_twitter_ads', 'raw_twitter-ads_conversion-tag_*') }}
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
        CAST(line_item_product_type AS STRING) AS media_buy_type,
        CAST(line_item_placements AS STRING) AS media_buy_section,
        CAST(line_item_goal AS STRING) AS media_buy_goal,
        CAST(line_item_total_budget_amount_local_micro AS NUMERIC) AS media_buy_budget,
        CAST(line_item_bid_amount_local_micro AS NUMERIC) AS media_buy_bid_amount_local_micro,

        -- Creative
        CAST(tweet_id AS STRING) AS creative_id,
        CAST(tweet_name AS STRING) AS creative_name,
        CAST(tweet AS STRING) AS creative_tweet,
        SAFE_CAST(tweet_created_at AS TIMESTAMP) AS creative_created_at,

        -- Conversions
        {{ dbt_measure_utils.generate_surrogate_key(['segment_name']) }} AS conversion_id,
        CAST(segment_name AS STRING) AS conversion_name,

        -- Currency
        CAST(campaign_currency AS STRING) AS currency,

        -- Placement
        CAST(placement AS STRING) AS placement,

        -- Segment
        CAST(segment_value AS STRING) AS segment_value,

        -- Conversion Metrics 
        CAST(conversion_custom_post_engagement AS INTEGER) AS post_engagement_conversions,
        CAST(conversion_custom_post_view AS INTEGER) AS post_view_conversions,
        CAST(conversion_purchases_sale_amount AS NUMERIC) AS revenue,
        COALESCE(CAST(conversion_site_visits AS INTEGER), 0) AS visits,
        COALESCE(CAST(conversion_auto_created_conversion_landing_page_view AS INTEGER), 0) AS landing_page_views,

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
            'conversion_id',
            'currency',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
