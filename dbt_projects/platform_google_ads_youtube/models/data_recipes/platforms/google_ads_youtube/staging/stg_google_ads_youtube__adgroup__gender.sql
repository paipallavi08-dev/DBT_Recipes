{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "google_ads_youtube"],
        enabled = var('include_google_ads_youtube', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_ads_youtube', 'raw_google-ads_youtube-gender_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'day') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(day AS DATE) AS event_date,

        -- Advertiser
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(customer_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,

        -- Media Buy
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group AS STRING) AS media_buy_name,

        -- Platform Attributes (Gender)
        -- Generate platform_attributes_id with 'gender' type label to distinguish from age
        {{ dbt_measure_utils.generate_surrogate_key(['ad_group_criterion_gender_type', "'gender'"]) }} AS platform_attributes_id,
        CAST(ad_group_criterion_gender_type AS STRING) AS gender,

        -- Currency
        CAST(currency AS STRING) AS currency,

        -- Cost Metrics
        COALESCE(CAST(cost AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Video Metrics
        COALESCE(CAST(video_played_to_25_ AS NUMERIC), 0) AS video_completions_25_perc,
        COALESCE(CAST(video_played_to_50_ AS NUMERIC), 0) AS video_completions_50_perc,
        COALESCE(CAST(video_played_to_75_ AS NUMERIC), 0) AS video_completions_75_perc,
        COALESCE(CAST(video_played_to_100_ AS NUMERIC), 0) AS video_completions_perc,
        COALESCE(CAST(views AS INTEGER), 0) AS video_views,

        -- Conversion Metrics
        COALESCE(CAST(conversions AS NUMERIC), 0) AS conversions,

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
            'platform_attributes_id',
            'currency',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
