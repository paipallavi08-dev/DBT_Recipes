{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "criteo"],
        enabled = var('include_criteo', false)
    )
}}

WITH staged_criteo__ads AS (
    SELECT * FROM {{ ref('stg_criteo__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_criteo__ad AS (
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
                category_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM staged_criteo__ads
    QUALIFY row_num = 1
),

aggregated_criteo__ad AS (
    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        currency,
        device_id,

        -- Metrics
        SUM(clicks) AS clicks,
        SUM(costs) AS costs,
        SUM(impressions) AS impressions,
        SUM(app_installs) AS app_installs,
        SUM(leads) AS leads,
        SUM(post_click_revenue) AS post_click_revenue,
        SUM(post_impression_revenue) AS post_impression_revenue,
        SUM(revenue) AS revenue,
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(conversions) AS conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_criteo__ad
    {{ dbt_measure_utils.group_by (n = 7) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'device_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_criteo__ad
