{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_ads"],
        enabled = var('include_google_ads', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_ads', 'raw_google-ads_dimensional-report_*') }}
),

transformations AS (
    SELECT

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
        CAST(campaign_state AS STRING) AS campaign_status,
        CAST(start_date AS DATE) AS campaign_start_date,
        CAST(end_date AS DATE) AS campaign_end_date,
        CAST(advertising_channel AS STRING) AS campaign_type,
        CAST(optimization_goal_types AS STRING) AS campaign_goal_type,

        -- Media Buy
        CAST(ad_group_id AS STRING) AS media_buy_id,
        CAST(ad_group AS STRING) AS media_buy_name,
        CAST(ad_group_type AS STRING) AS media_buy_type,

        -- Creative
        CAST(ad_id AS STRING) AS creative_id,
        CAST(ad_name AS STRING) AS creative_name,
        CAST(ad_state AS STRING) AS creative_status,
        CAST(ad_type AS STRING) AS creative_type,
        CAST(display_url AS STRING) AS creative_display_url,
        CAST(final_url AS STRING) AS creative_final_url,
        CAST(ad_tracking_url_template AS STRING) AS creative_tracking_url_template,
        CAST(description_line_1 AS STRING) AS creative_title_name,
        CAST(headline_1 AS STRING) AS creative_headline,
        CAST(image_height AS STRING) AS creative_height,
        CAST(image_width AS STRING) AS creative_width,
        CAST(ad_group_ad_labels AS STRING) AS creative_label,

        -- Metadata
        table_suffix AS table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'exchange_id',
        'device_id',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
