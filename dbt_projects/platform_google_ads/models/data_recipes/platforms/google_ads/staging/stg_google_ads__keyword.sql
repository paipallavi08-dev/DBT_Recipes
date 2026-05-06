{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_ads', 'raw_google-ads_keyword-performance-report_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'day') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(day AS DATE) AS event_date,

        -- Exchange
        {{ dbt_measure_utils.generate_surrogate_key(['network']) }} AS exchange_id,
        CAST(network AS STRING) AS exchange_name,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['device']) }} AS device_id,
        CAST(device AS STRING) AS device_category,

        -- Advertiser
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(customer_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,

        -- Media Buy
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group AS STRING) AS media_buy_name,
        CAST(ad_group_type AS STRING) AS media_buy_type,

        -- Keyword
        CAST(ad_group_criterion_id AS STRING) AS keyword_id,
        CAST(ad_group_criterion_keyword_text AS STRING) AS keyword_name,
        CAST(ad_group_criterion_status AS STRING) AS keyword_status,
        CAST(ad_group_criterion_type AS STRING) AS keyword_type,
        CAST(ad_group_criterion_quality_score AS STRING) AS keyword_quality_score,
        CAST(ad_group_criterion_keyword_match_type AS STRING) AS keyword_match_type,
        CAST(ad_group_criterion_landing_page_quality_score AS STRING) AS landing_page_experience,

        -- Currency & Cost Metrics
        CAST(currency AS STRING) AS currency,
        COALESCE(CAST(cost AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(active_view_viewable_impressions AS INTEGER), 0) AS impressions_viewable,
        COALESCE(CAST(gmail_clicks_to_website AS INTEGER), 0) AS gmail_clicks_to_website,
        COALESCE(CAST(gmail_forwards AS INTEGER), 0) AS gmail_forwards,
        COALESCE(CAST(gmail_saves AS INTEGER), 0) AS gmail_saves,

        -- Video Metrics
        COALESCE(CAST(views AS INTEGER), 0) AS video_views,

        -- Conversion Metrics
        COALESCE(CAST(conversions AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(total_conversion_value AS NUMERIC), 0) AS conversions_value,
        COALESCE(CAST(view_through_conversions AS NUMERIC), 0) AS post_impression_conversions,

        -- Search Metrics
        COALESCE(CAST(search_impression_share AS NUMERIC), 0) AS search_impression_share,
        COALESCE(CAST(search_lost_impression_share__rank_ AS NUMERIC), 0) AS search_lost_impression_share_rank,
        COALESCE(CAST(search_lost_top_impression_share__budget_ AS NUMERIC), 0) AS search_lost_top_impression_share_budget,
        COALESCE(CAST(search_lost_absolute_top_impression_share__budget_ AS NUMERIC), 0) AS search_lost_absolute_top_impression_share_budget, -- noqa: LT05

        -- Metadata
        table_suffix AS table_suffix

    FROM source
)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'exchange_id',
        'device_id',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'keyword_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
