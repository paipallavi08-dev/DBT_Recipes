{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH stg_google_ads__campaign_conversion AS (
    SELECT * FROM {{ ref('stg_google_ads__campaign_conversion') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_google_ads__campaign_conversion AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                exchange_id,
                device_id,
                advertiser_id,
                campaign_id,
                conversion_id,
                conversion_category
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_ads__campaign_conversion
    QUALIFY row_num = 1
),

transform_google_ads__campaign_conversion AS (
    SELECT

        -- Date
        event_date,

        -- Exchange
        exchange_id,

        -- Device
        device_id,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Conversion
        conversion_id,

        -- Currency & Cost Metrics
        currency,
        revenue,

        -- Conversion Metrics
        conversions,
        conversions_value,
        all_conversions,
        all_conversions_value,
        cross_device_conversions,
        post_impression_conversions,

        -- Metadata
        insertion_timestamp

    FROM dedup_google_ads__campaign_conversion

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'exchange_id',
        'device_id',
        'advertiser_id',
        'campaign_id',
        'conversion_id'
    ]) }} AS unique_identifier_key,
    *
FROM transform_google_ads__campaign_conversion
