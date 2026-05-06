{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_dv360"],
        enabled = var('include_google_dv360', false)
    )
}}

WITH stg_google_dv360__ad_conversion AS (
    SELECT * FROM {{ ref('stg_google_dv360__ad_conversion') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_google_dv360__ad_conversion AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                creative_height,
                creative_width,
                conversion_id,
                exchange_id,
                country,
                device_id,
                cm360_placement_id,
                currency
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_google_dv360__ad_conversion
    QUALIFY row_num = 1
),

aggregated_google_dv360__ad_conversion AS (
    SELECT

        event_date,

        -- Dimensions Reference
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,
        exchange_id,
        conversion_id,
        cm360_placement_id,

        -- Dimensions
        country,
        device_id,
        currency,

        -- Conversion Metrics
        SUM(conversions) AS conversions,
        SUM(cm360_post_click_revenue + cm360_post_view_revenue) AS revenue,
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,


        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dedup_stg_google_dv360__ad_conversion
    {{ dbt_measure_utils.group_by (n = 11) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'exchange_id',
        'conversion_id',
        'country',
        'device_id',
        'cm360_placement_id',
        'currency'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_google_dv360__ad_conversion
