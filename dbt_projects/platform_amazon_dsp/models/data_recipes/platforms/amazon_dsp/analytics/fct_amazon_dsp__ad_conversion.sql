{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "amazon_dsp"],
        enabled = var('include_amazon_dsp', false)
    )
}}

WITH dwh_amazon_dsp__ad_conversion AS (
    SELECT * FROM {{ ref('dwh_amazon_dsp__ad_conversion') }}
    WHERE
        1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

aggregated_amazon_dsp__ad_conversion AS (
    SELECT

        event_date,
        advertiser_id,
        campaign_id,
        media_buy_id,
        creative_id,

        -- Conversions
        conversion_id,

        -- Conversion Metrics
        SUM(conversions) AS conversions,
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dwh_amazon_dsp__ad_conversion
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
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_amazon_dsp__ad_conversion
