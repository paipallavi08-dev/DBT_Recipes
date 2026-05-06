{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = 'warehouse',
        tags = ["warehouse", "ttd"],
        enabled = false
    )
}}

WITH staged_ttd_ads AS (
    SELECT * FROM {{ ref("stg_ttd__ad") }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'event_date') }}
),

conversion_tag_1 AS (

    {{ ttd_conversion_tag_query('1') }}

),

conversion_tag_2 AS (

    {{ ttd_conversion_tag_query('2') }}

),

conversion_tag_3 AS (

    {{ ttd_conversion_tag_query('3') }}

),

conversion_tag_4 AS (

    {{ ttd_conversion_tag_query('4') }}

),

conversion_tag_5 AS (

    {{ ttd_conversion_tag_query('5') }}

),

all_conversion_tags_unioned AS (

    SELECT * FROM conversion_tag_1

    UNION ALL

    SELECT * FROM conversion_tag_2

    UNION ALL

    SELECT * FROM conversion_tag_3

    UNION ALL

    SELECT * FROM conversion_tag_4

    UNION ALL

    SELECT * FROM conversion_tag_5

),

aggregated_ttd__conversions AS (

    SELECT
        event_date,
        advertiser_id,
        campaign_id,
        {{ dbt_measure_utils.generate_surrogate_key([ 'conversion_name' ]) }} AS conversion_id,
        conversion_name,
        creative_id,
        media_buy_id,
        currency,
        SUM(post_click_conversions) AS post_click_conversions,
        SUM(post_impression_conversions) AS post_impression_conversions,
        SUM(conversions) AS conversions,
        MAX(insertion_timestamp) AS insertion_timestamp

    FROM all_conversion_tags_unioned
    {{ dbt_measure_utils.group_by (n = 8) }}

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'advertiser_id',
            'campaign_id',
            'creative_id',
            'media_buy_id',
            'currency',
            'event_date',
            'conversion_id'
        ]) }} AS unique_identifier_key,
    *
FROM aggregated_ttd__conversions
