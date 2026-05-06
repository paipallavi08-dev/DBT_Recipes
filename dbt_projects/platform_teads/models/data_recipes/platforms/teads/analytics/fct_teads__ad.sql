{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "teads"],
        schema = 'analytics',
        enabled = var('include_teads', false)
    )
}}

WITH staged_teads__ad AS (
    SELECT * FROM {{ ref('stg_teads__ad') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_teads__ad AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                seat_id,
                campaign_id,
                media_buy_id,
                creative_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM staged_teads__ad
    QUALIFY row_num = 1
),

aggregated_teads__ad AS (
    SELECT
        event_date,
        advertiser_id,
        seat_id,
        campaign_id,
        media_buy_id,
        creative_id,

        -- Currency & Cost Metric
        currency,
        budget_spent,
        budget_delivered,
        budget_delivered_advertising_value,
        budget_spent_ad_manager_fee,

        -- Delivery Metrics
        clicks,
        impressions,
        impressions_viewable,

        -- Video Metrics
        video_completions,
        video_starts,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_teads__ad

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'advertiser_id',
            'seat_id',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'currency'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_teads__ad
