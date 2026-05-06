{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "adform"],
        enabled = var('include_adform', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_adform', 'raw_adform_conversion-tags_*') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (
    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(clientid AS STRING) AS advertiser_id,

        -- Campaign
        CAST(campaignid AS STRING) AS campaign_id,

        -- Media Buy
        CAST(lineitemid AS STRING) AS media_buy_id,

        -- Creative
        CAST(bannerid AS STRING) AS creative_id,

        -- Site
        CAST(mediaid AS STRING) AS site_id,
        CAST(media AS STRING) AS site_name,

        -- Conversions
        CAST(pageid AS STRING) AS conversion_id,

        -- Conversion Metrics
        CAST(conversions AS NUMERIC) AS conversions,
        CAST(conversions__adinteraction_postimpression_ AS INTEGER) AS post_impression_conversions,
        CAST(conversions__adinteraction_postclick_ AS INTEGER) AS post_click_conversions,
        CAST(sales__adinteraction_postimpression_ AS NUMERIC) AS post_impression_revenue,
        CAST(sales__adinteraction_postclick_ AS NUMERIC) AS post_click_revenue,

        -- Metadata
        table_suffix AS table_suffix

    FROM source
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
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
