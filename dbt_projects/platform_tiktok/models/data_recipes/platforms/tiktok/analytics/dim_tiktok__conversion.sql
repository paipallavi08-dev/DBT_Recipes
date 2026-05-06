{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "tiktok"],
        schema = 'analytics',
        enabled = var('include_tiktok', false)
    )
}}

WITH

stg_tiktok__ad_conversion AS (
    SELECT
        '1_Device' AS granularity,
        conversion_id,
        conversion_name,
        insertion_timestamp
    FROM {{ ref('stg_tiktok__ad_conversion') }}
),

stg_tiktok__ad_conversion__age_gender AS (
    SELECT
        '2_Age_Gender' AS granularity,
        conversion_id,
        conversion_name,
        insertion_timestamp
    FROM {{ ref('stg_tiktok__ad_conversion__age_gender') }}
),

union_ctes AS (

    SELECT * FROM stg_tiktok__ad_conversion
    UNION ALL
    SELECT * FROM stg_tiktok__ad_conversion__age_gender

),

transformations AS (
    SELECT
        base.granularity,
        base.conversion_id,
        {{ platform_data_mapping.apply_data_hygiene_fields(
            lookup_dimension = "conversion_name",
            lookup_source_column = "conversion_name",
            table_alias = "hygiene_lookup",
            target_column = "conversion_name"
        ) }}
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_data_hygiene_join(
        lookup_dimension = "conversion_name",
        lookup_source_column = "conversion_name",
        table_alias = "hygiene_lookup"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY conversion_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
