{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "microsoft_ads"],
        enabled = var('include_microsoft_ads', false)
    )
}}

WITH dwh_microsoft_ads__ad_conversion AS (
    SELECT * FROM {{ ref('dwh_microsoft_ads__ad_conversion') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_dwh_microsoft_ads__ad_conversion AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                device_id,
                exchange_id,
                conversion_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM dwh_microsoft_ads__ad_conversion
    QUALIFY row_num = 1
),

aggregated_microsoft_ads__ad_conversion AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Creative
        creative_id,

        -- Device
        device_id,

        -- Exchange
        exchange_id,

        -- Conversion
        conversion_id,

        -- Currency & Cost Metrics
        currency,
        SUM(costs) AS costs,
        SUM(revenue) AS revenue,

        -- Delivery Metrics
        SUM(clicks) AS clicks,
        SUM(impressions) AS impressions,

        -- Conversion Metrics
        SUM(conversions) AS conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_dwh_microsoft_ads__ad_conversion
    {{ dbt_measure_utils.group_by (n = 9) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'device_id',
            'exchange_id',
            'conversion_id',
            'currency'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_microsoft_ads__ad_conversion
