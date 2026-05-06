{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "xandr"],
        enabled = var('include_xandr', false)
    )
}}

WITH stg_xandr__ad_conversion AS (
    SELECT * FROM {{ ref('stg_xandr__ad_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_xandr__ad_conversion AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                campaign_name,
                insertion_order_id,
                line_item_id,
                creative_id,
                creative_size,
                conversion_id,
                deal_id,
                currency,
                country_code
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_xandr__ad_conversion
    QUALIFY row_num = 1
),

aggregated_xandr__ad_conversion AS (
    SELECT

        --Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        insertion_order_id AS campaign_id,

        -- Media Buy
        line_item_id AS media_buy_id,

        -- Creative
        creative_id,

        -- Conversion
        conversion_id,

        -- Deal
        deal_id,

        -- Dimensions
        strategy_id,
        strategy_name,
        currency,
        country_code,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,

        -- Cost Metrics
        SUM(costs) AS costs,
        SUM(revenue_actual) AS revenue_actual,
        SUM(post_impression_revenue + post_click_revenue) AS revenue,
        SUM(cpm) AS cpm,

        -- Video Metrics
        SUM(video_completions_25_perc) AS video_completions_25_perc,
        SUM(video_completions_50_perc) AS video_completions_50_perc,
        SUM(video_completions_75_perc) AS video_completions_75_perc,
        SUM(video_completions) AS video_completions,
        SUM(video_plays) AS video_plays,
        SUM(view_measured_impressions) AS view_measured_impressions,
        SUM(viewable_impressions) AS viewable_impressions,

        -- Conversion Metrics
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_click_revenue) AS post_click_revenue,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(post_impression_revenue) AS post_impression_revenue,
        SUM(conversions) AS conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp


    FROM dedup_xandr__ad_conversion
    {{ dbt_measure_utils.group_by (n = 11) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'conversion_id',
            'deal_id',
            'currency',
            'country_code'
        ]) }} AS unique_identifier_key,
    *
FROM
    aggregated_xandr__ad_conversion
