{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "google_dv360_youtube"],
        enabled = var('include_google_dv360_youtube', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_dv360_youtube', 'raw_google-dv360_trueview-conversion-report_*') }}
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
        CAST(insertion_order_pacing_amount AS NUMERIC) AS campaign_budget,
        CAST(partner_id AS STRING) AS campaign_partner_id,
        CAST(partner AS STRING) AS campaign_partner_name,

        -- Media Buy
        CAST(line_item_id AS STRING) AS media_buy_id,
        CAST(line_item AS STRING) AS media_buy_name,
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

        -- Video
        CAST(youtube_ad_id AS STRING) AS video_id,
        CAST(youtube_ad AS STRING) AS video_title,
        CAST(youtube_ad_group_id AS STRING) AS video_group_id,
        CAST(youtube_ad_group AS STRING) AS video_group_title,

        -- Dimensions
        CAST(advertiser_currency AS STRING) AS currency,

        -- Conversion Metrics
        COALESCE(CAST(conversions AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(view_through_conversion AS NUMERIC), 0) AS post_impression_conversions,
        COALESCE(CAST(store_visit_conversions AS NUMERIC), 0) AS store_visit_conversions,
        COALESCE(CAST(total_conversion_value__adv_currency_ AS NUMERIC), 0) AS total_conversion_value,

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
        'video_id',
        'currency',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
