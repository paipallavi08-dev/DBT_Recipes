{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "adform"],
        enabled = var('include_adform', false)
    )
}}

WITH dwh_adform__ad_conversion AS (
    SELECT * FROM {{ ref('dwh_adform__ad_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

aggregated_adform__ad_conversions AS (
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

        -- Site
        site_id,

        -- Conversions
        conversion_id,

        -- Currency
        currency,

        -- Conversion Metrics
        SUM(conversions) AS conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_impression_revenue) AS post_impression_revenue,
        SUM(post_click_revenue) AS post_click_revenue,
        SUM(post_impression_revenue + post_click_revenue) AS revenue,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dwh_adform__ad_conversion
    {{ dbt_measure_utils.group_by (n = 8) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'site_id',
        'conversion_id',
        'currency'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_adform__ad_conversions
