{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "ttd"],
        enabled = false
    )
}}

WITH

dwh_ttd__conversions AS (
    SELECT * FROM {{ ref("dwh_ttd__ad_conversion") }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

refinement AS (
    SELECT

        -- Dimensions
        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        conversion_id,
        currency,
        -- Measures
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(conversions) AS conversions,

        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dwh_ttd__conversions
    {{ dbt_measure_utils.group_by (n = 7) }}
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'campaign_id',
            'advertiser_id',
            'media_buy_id',
            'creative_id',
            'conversion_id',
            'currency'
        ]) }} AS unique_identifier_key,
    *
FROM refinement
