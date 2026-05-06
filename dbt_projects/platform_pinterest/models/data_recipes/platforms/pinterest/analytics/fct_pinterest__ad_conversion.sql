{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "pinterest"],
        schema = 'analytics',
        enabled = var('include_pinterest', false)
    )
}}

WITH dwh_pinterest__ad_conversion AS (
    SELECT * FROM {{ ref('dwh_pinterest__ad_conversion') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

aggregated_pinterest__ad_conversion AS (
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

        -- Conversions
        conversion_id,

        -- Conversion Metrics
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_view_conversions) AS post_view_conversions,
        SUM(post_click_conversions + post_view_conversions) AS conversions,

        -- Revenue Metrics
        SUM(post_click_revenue) AS post_click_revenue,
        SUM(post_view_revenue) AS post_view_revenue,
        SUM(post_click_revenue + post_view_revenue) AS revenue,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dwh_pinterest__ad_conversion
    {{ dbt_measure_utils.group_by (n = 6) }}


)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'conversion_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_pinterest__ad_conversion
