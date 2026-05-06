{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH stg_google_sa360__campaign_conversion AS (
    SELECT * FROM {{ ref('stg_google_sa360__campaign_conversion') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_google_sa360__campaign_conversion AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                conversion_id,
                site_id,
                device_id,
                exchange_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_sa360__campaign_conversion
    QUALIFY row_num = 1
),

aggregated_google_sa360__campaign_conversion AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Conversion
        conversion_id,

        -- Site
        site_id,

        -- Device
        device_id,

        -- Exchange
        exchange_id,

        -- Currency
        currency,

        -- Conversion Metrics
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(conversions) AS conversions,
        SUM(all_conversions) AS all_conversions,
        SUM(revenue) AS revenue,
        SUM(cross_device_conversions) AS cross_device_conversions,
        SUM(cross_device_conversions_value) AS cross_device_conversions_value,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp


    FROM dedup_google_sa360__campaign_conversion
    {{ dbt_measure_utils.group_by (n = 8) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'conversion_id',
        'site_id',
        'device_id',
        'exchange_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_google_sa360__campaign_conversion
