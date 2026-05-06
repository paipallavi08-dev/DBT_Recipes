{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH stg_google_ads__keyword AS (
    SELECT * FROM {{ ref('stg_google_ads__keyword') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_google_ads__keyword AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                exchange_id,
                device_id,
                advertiser_id,
                campaign_id,
                media_buy_id,
                keyword_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_ads__keyword
    QUALIFY row_num = 1
),

aggregated_google_ads__keyword AS (
    SELECT

        -- Date
        event_date,

        -- Exchange
        exchange_id,

        -- Device
        device_id,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Keyword
        keyword_id,

        -- Currency & Cost Metrics
        currency,
        costs,

        -- Delivery Metrics
        clicks,
        impressions,
        impressions_viewable,
        gmail_clicks_to_website,
        gmail_forwards,
        gmail_saves,

        -- Conversion Metrics
        conversions,
        conversions_value,
        post_impression_conversions,

        --  Video Metrics
        video_views,

        -- Search Metrics
        search_impression_share,
        search_lost_impression_share_rank,
        search_lost_top_impression_share_budget,
        search_lost_absolute_top_impression_share_budget,
        ROUND(SAFE_DIVIDE(impressions, search_impression_share), 2) AS total_impression,

        -- Metadata
        insertion_timestamp

    FROM dedup_google_ads__keyword

),

calculated_search_metrics AS (
    SELECT

        -- Date
        event_date,

        -- Exchange
        exchange_id,

        -- Device
        device_id,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Keyword
        keyword_id,

        -- Currency & Cost Metrics
        currency,
        costs,

        -- Delivery Metrics
        clicks,
        impressions,
        impressions_viewable,
        gmail_clicks_to_website,
        gmail_forwards,
        gmail_saves,

        -- Conversion Metrics
        conversions,
        conversions_value,
        post_impression_conversions,

        --  Video Metrics
        video_views,

        -- Search Metrics
        search_impression_share,
        search_lost_impression_share_rank,
        search_lost_top_impression_share_budget,
        search_lost_absolute_top_impression_share_budget,
        total_impression,
        ROUND((total_impression * search_lost_impression_share_rank), 2) AS total_impression_lost_by_rank,
        ROUND((total_impression * search_lost_top_impression_share_budget), 2) AS total_impression_lost_by_budget,

        -- Metadata
        insertion_timestamp

    FROM aggregated_google_ads__keyword

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'exchange_id',
        'device_id',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'keyword_id'
    ]) }} AS unique_identifier_key,
    *
FROM calculated_search_metrics
