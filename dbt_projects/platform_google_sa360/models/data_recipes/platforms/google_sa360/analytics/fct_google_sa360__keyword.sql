{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH stg_google_sa360__keyword AS (
    SELECT * FROM {{ ref('stg_google_sa360__keyword') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google_sa360__keyword AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                keyword_id,
                creative_id,
                site_id,
                device_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_sa360__keyword
    QUALIFY row_num = 1
),

aggregated_google_sa360__keyword AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Keyword
        keyword_id,

        -- Site
        site_id,

        -- Device
        device_id,

        -- Cost Metrics
        SUM({{ dbt_measure_utils.convert_micros('costs') }}) AS costs,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,
        SUM(visits) AS visits,
        SUM(post_impression_conversions) AS post_impression_conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google_sa360__keyword
    {{ dbt_measure_utils.group_by (n = 7) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'keyword_id',
        'site_id',
        'device_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_google_sa360__keyword
