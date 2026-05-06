{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_sa360', 'raw_google-search-ads_keyword-performance_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'CAST(date AS DATE)') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Account
        {{ dbt_measure_utils.generate_surrogate_key(['customer_account_type']) }} AS site_id,
        CAST(customer_account_type AS STRING) AS site_name,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['device']) }} AS device_id,
        CAST(device AS STRING) AS device_category,

        -- Advertiser
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(customer_descriptive_name AS STRING) AS advertiser_name,
        CAST(customer_manager_id AS STRING) AS customer_manager_id,
        CAST(customer_manager_descriptive_name AS STRING) AS campaign_agency,
        CAST(customer_sub_manager_id AS STRING) AS campaign_advertiser_id,
        CAST(customer_sub_manager_descriptive_name AS STRING) AS campaign_advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(campaign_status AS STRING) AS campaign_status,

        -- Media Buy
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group_name AS STRING) AS media_buy_name,

        -- Creative
        {{ dbt_measure_utils.generate_surrogate_key(['ad_group_ad_name']) }} AS creative_id,
        CAST(ad_group_ad_name AS STRING) AS creative_name,
        CAST(ad_group_ad_text_ad_headline AS STRING) AS creative_headline,
        CAST(ad_group_ad_type AS STRING) AS creative_type,

        -- Keyword
        CAST(ad_group_criterion_criterion_id AS STRING) AS keyword_id,
        CAST(ad_group_criterion_keyword_text AS STRING) AS keyword_name,
        CAST(ad_group_criterion_status AS STRING) AS keyword_status,
        CAST(ad_group_criterion_final_urls AS STRING) AS keyword_final_urls,
        CAST(ad_group_criterion_keyword_match_type AS STRING) AS keyword_match_type,
        CAST(ad_group_criterion_quality_info_quality_score AS STRING) AS keyword_quality_score,

        -- Cost Metrics
        COALESCE(CAST(cost_micros AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(visits AS INTEGER), 0) AS visits,
        COALESCE(CAST(client_account_view_through_conversions AS INTEGER), 0) AS post_impression_conversions,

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
        'keyword_id',
        'creative_id',
        'site_id',
        'device_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
