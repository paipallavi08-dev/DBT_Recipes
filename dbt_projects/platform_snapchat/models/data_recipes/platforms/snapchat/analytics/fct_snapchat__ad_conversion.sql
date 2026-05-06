{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "snapchat"],
        enabled = var('include_snapchat', false)
    )
}}

WITH dwh_snapchat__ad_conversion AS (
    SELECT * FROM {{ ref('dwh_snapchat__ad_conversion') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

aggregated_snapchat__ad_conversion AS (

    SELECT

        event_date,

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Media Buy
        media_buy_id,

        -- Creative
        creative_id,

        -- Conversion
        conversion_id,

        -- Measures
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(conversions) AS conversions,

        -- Metadata
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM dwh_snapchat__ad_conversion
    {{ dbt_measure_utils.group_by (n = 6) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'event_date',
            'campaign_id',
            'media_buy_id',
            'creative_id',
            'conversion_id'
    ]) }} AS unique_identifier_key,
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    *
FROM aggregated_snapchat__ad_conversion
