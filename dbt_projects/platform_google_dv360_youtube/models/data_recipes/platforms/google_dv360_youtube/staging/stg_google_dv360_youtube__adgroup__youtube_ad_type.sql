{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "google_dv360_youtube"],
        enabled = var('include_google_dv360_youtube', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_dv360_youtube', 'raw_google-dv360_trueview-ad-performance-ad-type_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(advertiser_id AS STRING) AS advertiser_id,
        CAST(advertiser AS STRING) AS advertiser_name,

        -- Campaign
        CAST(insertion_order_id AS STRING) AS campaign_id,
        CAST(insertion_order AS STRING) AS campaign_name,
        CAST(partner_id AS STRING) AS campaign_partner_id,
        CAST(partner AS STRING) AS campaign_partner_name,

        -- Media Buy
        CAST(line_item_id AS STRING) AS media_buy_id,
        CAST(line_item AS STRING) AS media_buy_name,

        -- Video
        CAST(youtube_ad_type AS STRING) AS youtube_ad_type,

        -- Delivery Metrics
        COALESCE(CAST(clicks AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,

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
        'youtube_ad_type',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
