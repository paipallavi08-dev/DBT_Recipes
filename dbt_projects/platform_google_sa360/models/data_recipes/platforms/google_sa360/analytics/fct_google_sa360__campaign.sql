{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH stg_google_sa360__campaign AS (
    SELECT * FROM {{ ref('stg_google_sa360__campaign') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_google_sa360__campaign AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                site_id,
                device_id,
                exchange_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_sa360__campaign
    QUALIFY row_num = 1
),

aggregated_google_sa360__adgroup AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Site
        site_id,

        -- Device
        device_id,

        -- Exchange
        exchange_id,

        -- Currency
        currency,

        -- Cost Metrics
        {{ dbt_measure_utils.convert_micros('costs') }} AS costs,

        -- Delivery Metrics
        clicks,
        impressions,

        -- Search Metrics
        search_lost_impression_share_budget,
        search_lost_impression_share_rank,
        search_absolute_top_impression_share,
        absolute_top_impression_percentage,
        top_impression_percentage,
        search_impression_share,
        search_top_impression_share,
        content_impression_share,
        content_lost_impression_share_budget,
        content_lost_impression_share_rank,
        search_lost_absolute_top_impression_share_rank,

        -- Conversion Metrics
        conversions,
        post_impression_conversions,

        -- Metadata
        insertion_timestamp

    FROM dedup_google_sa360__campaign
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'site_id',
        'device_id',
        'exchange_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_google_sa360__adgroup
