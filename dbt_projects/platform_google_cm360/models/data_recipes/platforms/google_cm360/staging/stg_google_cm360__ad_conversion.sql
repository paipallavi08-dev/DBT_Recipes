{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_cm360', 'raw_google-cm360_conversion-tag_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,
        CAST(advertiser AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,

        -- Media Buy
        CAST(placement_id AS STRING) AS media_buy_id,
        CAST(NULL AS STRING) AS placement_external_id, -- Placeholder column. Data retrieval currently not possible; availability in Adverity varies by profile and is inconsistent.  
        CAST(placement AS STRING) AS media_buy_name,

        -- Ad
        CAST(ad_id AS STRING) AS ad_id,
        CAST(ad AS STRING) AS ad_name,

        -- Site
        CAST(site_id__cm360_ AS STRING) AS site_id,
        CAST(site__cm360_ AS STRING) AS site_name,
        CAST(site_keyname AS STRING) AS site_keyname,
        CAST(site__site_directory_ AS STRING) AS site_directory,
        CAST(site_id__site_directory_ AS STRING) AS site_directory_id,

        -- Creative
        CAST(creative_id AS STRING) AS creative_id,
        CAST(creative AS STRING) AS creative_name,
        CAST(placement_pixel_size AS STRING) AS creative_size,

        -- Conversions
        CAST(activity_id AS STRING) AS conversion_id,
        CAST(activity AS STRING) AS conversion_name,
        CAST(activity_group AS STRING) AS conversion_category,
        CAST(activity_group_id AS STRING) AS conversion_category_id,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['platform_type']) }} AS device_id,
        CAST(platform_type AS STRING) AS device_category,

        -- Currency
        CAST(currency AS STRING) AS currency,

        -- Conversion Metrics
        COALESCE(CAST(total_conversions AS NUMERIC), 0) AS conversions,
        COALESCE(CAST(total_revenue AS NUMERIC), 0) AS revenue,
        COALESCE(CAST(view_through_conversions AS NUMERIC), 0) AS post_impression_conversions,
        COALESCE(CAST(view_through_revenue AS NUMERIC), 0) AS post_impression_revenue,
        COALESCE(CAST(click_through_conversions AS NUMERIC), 0) AS post_click_conversions,
        COALESCE(CAST(click_through_revenue AS NUMERIC), 0) AS post_click_revenue,

        -- Metadata
        table_suffix AS table_suffix

    FROM source

)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'ad_id',
        'creative_size',
        'conversion_id',
        'device_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
