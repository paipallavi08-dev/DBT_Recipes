{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH dwh_google_sa360__ad_conversion AS (
    SELECT * FROM {{ ref('dwh_google_sa360__ad_conversion') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

aggregated_google_sa360__ad_conversion AS (
    SELECT

        -- Date
        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Creatived
        creative_id,

        -- Conversion
        conversion_id,

        -- Site
        site_id,

        -- Device
        device_id,

        -- Currency
        currency,

        -- Conversion Metrics
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(all_conversions) AS all_conversions,
        SUM(revenue) AS revenue,
        SUM(cross_device_conversions) AS cross_device_conversions,
        SUM(cross_device_conversions_value) AS cross_device_conversions_value,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp


    FROM dwh_google_sa360__ad_conversion
    {{ dbt_measure_utils.group_by (n = 9) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'conversion_id',
        'site_id',
        'device_id',
        'currency'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_google_sa360__ad_conversion
