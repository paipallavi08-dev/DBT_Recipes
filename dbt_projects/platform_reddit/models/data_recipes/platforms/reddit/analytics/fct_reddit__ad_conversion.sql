{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        tags = ["analytics", "reddit"],
        schema = 'analytics',
        enabled = var('include_reddit', false)
    )
}}

WITH dwh_reddit__ad_conversion AS (
    SELECT * FROM {{ ref('dwh_reddit__ad_conversion') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

aggregated_reddit__ad_conversion AS (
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

        -- Currency
        currency,

        -- Conversions
        conversion_id,

        -- Conversion Metrics
        conversions,

        -- Metadata
        insertion_timestamp

    FROM dwh_reddit__ad_conversion


)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'currency',
        'conversion_id'
    ]) }} AS unique_identifier_key,
    *
FROM aggregated_reddit__ad_conversion
