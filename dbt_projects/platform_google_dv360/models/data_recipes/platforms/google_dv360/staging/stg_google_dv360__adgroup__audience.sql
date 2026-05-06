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
    FROM {{ source('raw_google_dv360', 'raw_google-dv360_standard-audience-view_*') }}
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
        CAST(partner_id AS STRING) AS campaign_partner_id,
        CAST(partner AS STRING) AS campaign_partner_name,

        -- Media Buy
        CAST(line_item_id AS STRING) AS media_buy_id,
        CAST(line_item AS STRING) AS media_buy_name,
        CAST(line_item_type AS STRING) AS media_buy_buying_type,
        CAST(start_date AS DATE) AS media_buy_start_date,
        CAST(end_date AS DATE) AS media_buy_end_date,

        -- Audience
        CAST(audience_list_id AS STRING) AS audience_id,
        CAST(audience_list AS STRING) AS audience_name,
        CAST(audience_list_type AS STRING) AS audience_type,

        -- Dimensions
        CAST(advertiser_currency AS STRING) AS currency,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

        -- Cost Metrics
        COALESCE(CAST(revenue__adv_currency_ AS NUMERIC), 0) AS costs,
        COALESCE(CAST(total_media_cost__advertiser_currency_ AS NUMERIC), 0) AS media_cost,

        -- Video Metrics
        COALESCE(CAST(first_quartile_views__video_ AS INTEGER), 0) AS video_completions_25_perc,
        COALESCE(CAST(midpoint_views__video_ AS INTEGER), 0) AS video_completions_50_perc,
        COALESCE(CAST(third_quartile_views__video_ AS INTEGER), 0) AS video_completions_75_perc,
        COALESCE(CAST(complete_views__video_ AS INTEGER), 0) AS video_completions,
        COALESCE(CAST(starts__video_ AS INTEGER), 0) AS video_starts,

        -- Conversion Metrics
        COALESCE(CAST(post_click_conversions AS NUMERIC), 0) AS post_click_conversions,
        COALESCE(CAST(post_view_conversions AS NUMERIC), 0) AS post_impression_conversions,
        COALESCE(CAST(total_conversions AS NUMERIC), 0) AS conversions,

        -- Revenue Metrics
        COALESCE(CAST(cm360_post_click_revenue AS NUMERIC), 0) AS cm360_post_click_revenue,
        COALESCE(CAST(cm360_post_view_revenue AS NUMERIC), 0) AS cm360_post_view_revenue,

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
        'audience_id',
        'currency',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
