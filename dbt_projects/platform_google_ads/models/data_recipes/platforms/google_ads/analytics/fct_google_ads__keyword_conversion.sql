{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH stg_google_ads__keyword_conversion AS (
    SELECT * FROM {{ ref('stg_google_ads__keyword_conversion') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_google_ads__keyword_conversion AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                exchange_id,
                device_id,
                advertiser_id,
                campaign_id,
                media_buy_id,
                keyword_id,
                conversion_id,
                conversion_category
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_ads__keyword_conversion
    QUALIFY row_num = 1
),

aggregated_google_ads__keyword_conversion AS (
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

        -- Media Buy
        media_buy_id,

        -- Keyword
        keyword_id,

        -- Conversion
        conversion_id,

        -- Currency & Cost Metrics
        currency,
        SUM(revenue) AS revenue,

        -- Conversion Metrics
        SUM(conversions) AS conversions,
        SUM(all_conversions) AS all_conversions,
        SUM(cross_device_conversions) AS cross_device_conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_google_ads__keyword_conversion
    {{ dbt_measure_utils.group_by (n = 9) }}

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
        'conversion_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_google_ads__keyword_conversion
