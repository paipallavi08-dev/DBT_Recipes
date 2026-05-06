{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "ga4"],
        enabled = var('include_google_analytics_4', false)
    )
}}

WITH stg_ga4__device_report AS (
    SELECT * FROM {{ ref('stg_ga4__device_report') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

dedup_stg_ga4__device_report AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_date,
                property_id,
                campaign_name,
                source,
                medium,
                site_external_id,
                keyword_name,
                device_category,
                browser
            ORDER BY event_date DESC
        ) AS row_num
    FROM stg_ga4__device_report
    QUALIFY row_num = 1
),

aggregated_ga4__device_report AS (
    SELECT

        -- Date
        event_date,

        -- Property
        property_id,

        -- Campaign
        campaign_name,

        -- Session
        source,
        medium,
        keyword_name,

        -- Site
        site_external_id,
        site_name,

        -- Device
        device_category,
        browser,

        -- Metrics
        engaged_sessions,
        new_visits,
        time_on_site,
        transactions,
        transactions_revenue,
        visitors,
        visits,
        visitor_bounce_rate,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_ga4__device_report

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'property_id',
        'campaign_name',
        'source',
        'medium',
        'site_external_id',
        'keyword_name',
        'device_category',
        'browser'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_ga4__device_report
