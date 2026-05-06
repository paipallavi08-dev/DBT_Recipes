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
    FROM {{ source('raw_google_ads', 'raw_google-ads_conversion-action-keyword-performance-report_*') }}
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
        CAST(ad_group_criterion_quality_score AS STRING) AS keyword_quality_score,
        CAST(ad_group_criterion_keyword_match_type AS STRING) AS keyword_match_type,
        CAST(ad_group_criterion_landing_page_quality_score AS STRING) AS landing_page_experience,

        -- Conversion
        {{ dbt_measure_utils.generate_surrogate_key(['conversion_name']) }} AS conversion_id,
        CAST(conversion_name AS STRING) AS conversion_name,
        CAST(conversion_category AS STRING) AS conversion_category,

        -- Currency & Cost Metrics
        CAST(currency AS STRING) AS currency,
        COALESCE(CAST(revenue_micros AS NUMERIC), 0) AS revenue,

        -- Conversion Metrics
        COALESCE(CAST(conversions AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(all_conversions AS NUMERIC), 0) AS all_conversions,
        COALESCE(CAST(cross_device_conversions AS NUMERIC), 0) AS cross_device_conversions,
        COALESCE(CAST(view_through_conversions AS NUMERIC), 0) AS post_impression_conversions,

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
        'conversion_id',
        'conversion_category',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
