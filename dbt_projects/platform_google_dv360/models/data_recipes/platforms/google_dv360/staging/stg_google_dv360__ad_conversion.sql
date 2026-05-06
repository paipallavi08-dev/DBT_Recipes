{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "google_dv360"],
        enabled = var('include_google_dv360', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_dv360', 'raw_google-dv360_creative-performance_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),


transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,
        CAST(advertiser AS STRING) AS advertiser_name,

        -- Campaign
        CAST(insertion_order_id AS STRING) AS campaign_id,
        CAST(insertion_order AS STRING) AS campaign_name,
        CAST(insertion_order_status AS STRING) AS campaign_status,
        CAST(partner_id AS STRING) AS campaign_partner_id,
        CAST(partner AS STRING) AS campaign_partner_name,
        CAST(budget_segment_name AS STRING) AS campaign_budget_segment_name,
        CASE
            WHEN REGEXP_CONTAINS(budget_segment_start_date, r'^\d{4}/\d{1,2}/\d{1,2}$')
                THEN SAFE.PARSE_DATE('%Y/%m/%d', budget_segment_start_date)
        END AS campaign_budget_segment_start_date,
        CASE
            WHEN REGEXP_CONTAINS(budget_segment_end_date, r'^\d{4}/\d{1,2}/\d{1,2}$')
                THEN SAFE.PARSE_DATE('%Y/%m/%d', budget_segment_end_date)
        END AS campaign_budget_segment_end_date,
        CAST(insertion_order_io_objective AS STRING) AS campaign_objective,
        CAST(current_insertion_order_goal_type AS STRING) AS current_campaign_goal_type,
        CAST(insertion_order_kpi_type AS STRING) AS campaign_goal_type,
        CAST(PARSE_TIMESTAMP('%m/%d/%Y %H:%M', campaign_start_date) AS DATE) AS campaign_start_date,
        CAST(PARSE_TIMESTAMP('%m/%d/%Y %H:%M', campaign_end_date) AS DATE) AS campaign_end_date,
        CAST(insertion_order_pacing_amount AS NUMERIC) AS campaign_budget,

        -- Media Buy
        CAST(line_item_id AS STRING) AS media_buy_id,
        CAST(line_item AS STRING) AS media_buy_name,
        CAST(line_item_trueview_video_ad_formats AS STRING) AS media_buy_format,
        CAST(line_item_type AS STRING) AS media_buy_buying_type,
        CAST(media_type AS STRING) AS media_buy_type,
        CAST(line_item_budget_amount AS NUMERIC) AS media_buy_budget,
        CASE
            WHEN REGEXP_CONTAINS(line_item_start_date, r'^\d{1,2}/\d{1,2}/\d{4}$')
                THEN SAFE.PARSE_DATE('%m/%d/%Y', line_item_start_date)
            WHEN REGEXP_CONTAINS(line_item_start_date, r'^\d{4}-\d{2}-\d{2}$')
                THEN SAFE.PARSE_DATE('%Y-%m-%d', line_item_start_date)
        END AS media_buy_start_date,
        CASE
            WHEN REGEXP_CONTAINS(line_item_end_date, r'^\d{1,2}/\d{1,2}/\d{4}$')
                THEN SAFE.PARSE_DATE('%m/%d/%Y', line_item_end_date)
            WHEN REGEXP_CONTAINS(line_item_end_date, r'^\d{4}-\d{2}-\d{2}$')
                THEN SAFE.PARSE_DATE('%Y-%m-%d', line_item_end_date)
        END AS media_buy_end_date,
        CAST(line_item_status AS STRING) AS media_buy_status,

        -- Creative
        CAST(creative_id AS STRING) AS creative_id,
        CAST(creative AS STRING) AS creative_name,
        CAST(creative_height AS STRING) AS creative_height,
        CAST(creative_width AS STRING) AS creative_width,
        CAST(creative_size AS STRING) AS creative_size,
        CAST(creative_type AS STRING) AS creative_type,
        CAST(max_video_duration__seconds_ AS STRING) AS creative_max_video_duration_seconds,

        -- Exchange
        CAST(exchange_id AS STRING) AS exchange_id,
        CAST(exchange AS STRING) AS exchange_name,

        -- Conversions
        COALESCE(CAST(floodlight_activity_id AS STRING), '-1') AS conversion_id,
        CAST(floodlight_activity_name AS STRING) AS conversion_name,

        -- Other
        CAST(cm360_placement_id AS STRING) AS cm360_placement_id,

        -- Dimensions
        CAST(country AS STRING) AS country,
        CAST(advertiser_currency AS STRING) AS currency,
        {{ dbt_measure_utils.generate_surrogate_key(['device_type']) }} AS device_id,
        CAST(device_type AS STRING) AS device_category,

        -- Measures
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(engagements AS INTEGER), 0) AS engagements,
        COALESCE(CAST(revenue__adv_currency_ AS NUMERIC), 0) AS costs,
        COALESCE(CAST(media_cost__advertiser_currency_ AS NUMERIC), 0) AS media_cost,
        COALESCE(CAST(total_media_cost__usd_ AS NUMERIC), 0) AS total_media_cost_usd,
        COALESCE(CAST(media_cost_ecpm__adv_currency_ AS NUMERIC), 0) AS cpm,
        COALESCE(CAST(first_quartile_views__video_ AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(midpoint_views__video_ AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(third_quartile_views__video_ AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(complete_views__video_ AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(starts__video_ AS INTEGER), 0) AS video_starts,
        COALESCE(CAST(complete_listens__audio_ AS INTEGER), 0) AS audio_completions,
        COALESCE(CAST(active_view__viewable_impressions AS INTEGER), 0) AS impressions_viewable,
        COALESCE(CAST(active_view__measurable_impressions AS INTEGER), 0) AS impressions_measurable,
        COALESCE(CAST(
            active_view__impressions_audible_and_visible_at_completion AS INTEGER
        ), 0) AS impressions_audible_visible_completion,
        COALESCE(CAST(post_click_conversions AS NUMERIC), 0) AS post_click_conversions,
        COALESCE(CAST(post_view_conversions AS NUMERIC), 0) AS post_impression_conversions,
        COALESCE(CAST(total_conversions AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(cm360_post_click_revenue AS NUMERIC), 0) AS cm360_post_click_revenue,
        COALESCE(CAST(cm360_post_view_revenue AS NUMERIC), 0) AS cm360_post_view_revenue,
        COALESCE(CAST(skips__video_ AS NUMERIC), 0) AS video_skips,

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
        'creative_height',
        'creative_width',
        'conversion_id',
        'exchange_id',
        'country',
        'device_id',
        'cm360_placement_id',
        'currency',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
