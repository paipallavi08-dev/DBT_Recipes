{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH stg_google_cm360__ad_conversion AS (
    SELECT * FROM {{ ref('stg_google_cm360__ad_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google_cm360__ad_conversion AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                ad_id,
                creative_id,
                creative_size,
                conversion_id,
                device_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_cm360__ad_conversion
    QUALIFY row_num = 1
),

aggregated_google_cm360__ad_conversion AS (
    SELECT

        event_date,

        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        conversion_id,

        -- Device
        device_id,

        -- Currency
        currency,

        -- Site
        site_id,

        -- Conversion Metrics
        SUM(conversions) AS conversions,
        SUM(revenue) AS revenue,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(post_impression_revenue) AS post_impression_revenue,
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_click_revenue) AS post_click_revenue,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google_cm360__ad_conversion
    {{ dbt_measure_utils.group_by (n = 9) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'conversion_id',
        'device_id',
        'site_id'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_google_cm360__ad_conversion
