{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "ga4"],
        enabled = var('include_google_analytics_4', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_analytics_4', 'raw_google-analytics-data_ecommerce-report_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Property
        CAST(propertyid AS STRING) AS property_id,

        -- Campaign
        CAST(sessioncampaignname AS STRING) AS campaign_name,

        -- Session
        CAST(sessionsource AS STRING) AS source,
        CAST(sessionmedium AS STRING) AS medium,

        -- Site
        CAST(streamid AS STRING) AS site_external_id,
        CAST(streamname AS STRING) AS site_name,

        -- Page
        CAST(pagepath AS STRING) AS page_path,
        {{ extract_page_path(page_path) }}

        -- Product
        CAST(itemid AS STRING) AS product_key,
        CAST(itemname AS STRING) AS product_name,

        -- Metrics
        CAST(itemrevenue AS NUMERIC) AS product_revenue,
        CAST(firsttimepurchasers AS INTEGER) AS first_time_transactions,

        -- Metadata
        table_suffix AS table_suffix

    FROM source
)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'property_id',
        'campaign_name',
        'source',
        'medium',
        'site_external_id',
        'page_path',
        'product_key',
        'product_name',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
