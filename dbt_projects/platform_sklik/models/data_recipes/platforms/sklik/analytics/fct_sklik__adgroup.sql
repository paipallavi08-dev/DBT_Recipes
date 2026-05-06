{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "sklik"],
        schema = 'analytics',
        enabled = var('include_sklik', false)
    )
}}

WITH staged_sklik__adgroup AS (
    SELECT * FROM {{ ref('stg_sklik__adgroup') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_sklik__adgroup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM staged_sklik__adgroup
    QUALIFY row_num = 1
),

aggregated_sklik__adgroup AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Currency & Cost Metrics
        currency,
        SUM(costs) AS costs,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,

        -- Conversion Metrics
        SUM(conversions) AS conversions,
        SUM(conversions_value) AS conversions_value,

        -- Search Metrics
        AVG(position) AS position,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_sklik__adgroup
    {{ dbt_measure_utils.group_by (n = 5) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_sklik__adgroup
