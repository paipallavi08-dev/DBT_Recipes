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
    FROM {{ source('raw_twitter_ads', 'raw_twitter-ads_gender-ad-group_*') }}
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

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,

        -- Media Buy (line_item = ad group in Twitter)
        CAST(line_item_id AS STRING) AS media_buy_id,
        CAST(line_item_name AS STRING) AS media_buy_name,

        -- Creative (tweet = ad in Twitter)
        CAST(tweet_id AS STRING) AS creative_id,
        CAST(tweet_name AS STRING) AS creative_name,

        -- Demographics - Gender only (multi-source pattern)
        -- Generate platform_attributes_id with 'gender' type label to distinguish from age
        {{ dbt_measure_utils.generate_surrogate_key(['segment_value', "'gender'"]) }} AS platform_attributes_id,
        CAST(segment_value AS STRING) AS gender,
        CAST(segment_name AS STRING) AS segment_name,

        -- Currency
        CAST(campaign_currency AS STRING) AS currency,

        -- Cost Metrics
        COALESCE(CAST(costs AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Video Metrics
        COALESCE(CAST(video_views_25 AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(video_views_50 AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(video_views_75 AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(video_views_100 AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(video_total_views AS INTEGER), 0) AS video_views,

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
            'platform_attributes_id',
            'currency',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
