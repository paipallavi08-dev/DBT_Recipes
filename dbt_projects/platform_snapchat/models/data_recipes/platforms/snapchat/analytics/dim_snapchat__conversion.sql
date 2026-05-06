{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "snapchat"],
        enabled = var('include_snapchat', false)
    )
}}

WITH dwh_snapchat__ad_conversion AS (
    SELECT
        conversion_id,
        conversion_name,
        conversion_category,
        insertion_timestamp
    FROM {{ ref('dwh_snapchat__ad_conversion') }}
),

dwh_snapchat__ad_conversion__age_gender AS (
    SELECT
        conversion_id,
        conversion_name,
        conversion_category,
        insertion_timestamp
    FROM {{ ref('dwh_snapchat__ad_conversion__age_gender') }}
),

union_ctes AS (

    SELECT * FROM dwh_snapchat__ad_conversion
    UNION ALL
    SELECT * FROM dwh_snapchat__ad_conversion__age_gender

),

transformations AS (
    SELECT
        base.conversion_id,
        {{ platform_data_mapping.apply_data_hygiene_fields(
            lookup_dimension = "conversion_name",
            lookup_source_column = "conversion_name",
            table_alias = "hygiene_lookup",
            target_column = "conversion_name"
        ) }}
        base.conversion_category,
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
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
