{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["staging", "snapchat"],
        schema = 'staging',
        enabled = var('include_snapchat', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_snapchat', 'raw_snapchat_age-and-gender_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'CAST(date AS DATE)') }}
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

        -- Media Buy
        CAST(ad_squad_id AS STRING) AS media_buy_id,
        CAST(ad_squad_name AS STRING) AS media_buy_name,

        -- Creative
        CAST(ad_id AS STRING) AS creative_id,
        CAST(ad_name AS STRING) AS creative_name,

        -- Platform Attributes
        {{ dbt_measure_utils.generate_surrogate_key([
            'age_bucket',
            'gender',
        ]) }} AS platform_attributes_id,
        CAST(age_bucket AS STRING) AS age,
        CAST(gender AS STRING) AS gender,

        -- Other
        CAST(CAST(start_time AS TIMESTAMP) AS DATE) AS event_start_date,
        CAST(CAST(end_time AS TIMESTAMP) AS DATE) AS event_end_date,

        -- Currency & Cost Metric
        CAST(ad_account_currency AS STRING) AS currency,
        COALESCE(CAST(spend AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Engagement Metrics
        COALESCE(CAST(swipes AS INTEGER), 0) AS clicks,

        -- Conversions
        COALESCE(CAST(conversion_ad_view AS INTEGER), 0) AS conversion_ad_view,
        COALESCE(CAST(conversion_add_billing AS INTEGER), 0) AS conversion_add_billing,
        COALESCE(CAST(conversion_add_cart AS INTEGER), 0) AS conversion_add_cart,
        COALESCE(CAST(conversion_add_to_wishlist AS INTEGER), 0) AS conversion_add_to_wishlist,
        COALESCE(CAST(conversion_page_views AS INTEGER), 0) AS conversion_page_views,
        COALESCE(CAST(conversion_purchases AS INTEGER), 0) AS conversion_purchases,
        COALESCE(CAST(conversion_save AS INTEGER), 0) AS conversion_save,
        COALESCE(CAST(conversion_searches AS INTEGER), 0) AS conversion_searches,
        COALESCE(CAST(conversion_share AS INTEGER), 0) AS conversion_share,
        COALESCE(CAST(conversion_sign_ups AS INTEGER), 0) AS conversion_sign_ups,
        COALESCE(CAST(conversion_start_checkout AS INTEGER), 0) AS conversion_start_checkout,
        COALESCE(CAST(conversion_subscribe AS INTEGER), 0) AS conversion_subscribe,
        COALESCE(CAST(conversion_view_content AS INTEGER), 0) AS conversion_view_content,
        COALESCE(CAST(custom_event_1 AS INTEGER), 0) AS conversion_custom_event_1,
        COALESCE(CAST(custom_event_2 AS INTEGER), 0) AS conversion_custom_event_2,
        COALESCE(CAST(custom_event_3 AS INTEGER), 0) AS conversion_custom_event_3,
        COALESCE(CAST(custom_event_4 AS INTEGER), 0) AS conversion_custom_event_4,
        COALESCE(CAST(custom_event_5 AS INTEGER), 0) AS conversion_custom_event_5,
        -- Video Metrics
        COALESCE(CAST(video_views AS INTEGER), 0) AS video_views,
        COALESCE(CAST(view_completion AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(quartile_1 AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(quartile_2 AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(quartile_3 AS INTEGER), 0) AS video_completions_75_perc,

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
            'event_start_date',
            'event_end_date',
            'platform_attributes_id',
            'currency',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
