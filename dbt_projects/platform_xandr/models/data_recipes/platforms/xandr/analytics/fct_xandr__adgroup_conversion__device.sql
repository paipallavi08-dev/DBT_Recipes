{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "xandr"],
        enabled = var('include_xandr', false)
    )
}}

WITH stg_xandr__adgroup_conversion__device AS (
    SELECT * FROM {{ ref('stg_xandr__adgroup_conversion__device') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_xandr__adgroup_conversion__device AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                advertiser_name,
                campaign_id,
                campaign_name,
                insertion_order_id,
                line_item_id,
                conversion_id,
                currency,
                country_code,
                device_type
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_xandr__adgroup_conversion__device
    QUALIFY row_num = 1
),

aggregated_xandr__adgroup_conversion__device AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        insertion_order_id AS campaign_id,

        -- Media Buy
        line_item_id AS media_buy_id,

        -- Device
        device_type,

        -- Conversion
        conversion_id,

        -- Currency & Country
        currency,
        country_code,

        -- Strategy
        strategy_id,
        strategy_name,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,

        -- Cost Metrics
        SUM(costs) AS costs,
        SUM(revenue_actual) AS revenue_actual,

        -- Conversion Metrics
        SUM(conversions) AS conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_xandr__adgroup_conversion__device
    {{ dbt_measure_utils.group_by (n = 10) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'device_type',
            'conversion_id',
            'currency',
            'country_code'
        ]) }} AS unique_identifier_key,
    *
FROM
    aggregated_xandr__adgroup_conversion__device
