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
    FROM {{ source('raw_google_sa360', 'raw_google-search-ads_ad-report-conversions_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'CAST(date AS DATE)') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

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
        CAST(ad_group_status AS STRING) AS media_buy_status,

        -- Creative
        CAST(ad_group_ad_id AS STRING) AS creative_id,
        CAST(ad_group_ad_name AS STRING) AS creative_name,
        CAST(ad_group_ad_type AS STRING) AS creative_type,
        CAST(ad_group_ad_labels_name AS STRING) AS creative_label,
        CAST(ad_group_ad_text_ad_headline AS STRING) AS creative_headline,

        -- Conversion Dimensions
        COALESCE(
            CAST(conversion_action_name_floodlight_settings_activity_id AS STRING),
            {{ dbt_measure_utils.generate_surrogate_key(['conversion_action_name']) }}
        ) AS conversion_id,
        CAST(conversion_action_name AS STRING) AS conversion_name,
        CAST(
            conversion_action_name_floodlight_settings_activity_tag AS STRING
        ) AS conversion_tag,
        CAST(
            conversion_action_name_floodlight_settings_activity_group_tag AS STRING
        ) AS conversion_group_tag,

        -- Site
        {{ dbt_measure_utils.generate_surrogate_key(['customer_account_type']) }} AS site_id,
        CAST(customer_account_type AS STRING) AS site_name,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['device']) }} AS device_id,
        CAST(device AS STRING) AS device_category,

        -- Measures
        COALESCE(CAST(client_account_view_through_conversions AS NUMERIC), 0) AS post_impression_conversions,
        COALESCE(CAST(all_conversions AS NUMERIC), 0) AS all_conversions,
        COALESCE(CAST(all_conversions_value AS NUMERIC), 0) AS revenue,
        COALESCE(CAST(cross_device_conversions AS NUMERIC), 0) AS cross_device_conversions,
        COALESCE(CAST(cross_device_conversions_value AS NUMERIC), 0) AS cross_device_conversions_value,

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
        'conversion_id',
        'site_id',
        'device_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
