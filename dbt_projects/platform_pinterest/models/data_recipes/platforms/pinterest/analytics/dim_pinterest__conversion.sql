{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "pinterest"],
        schema = 'analytics',
        enabled = var('include_pinterest', false)
    )
}}

WITH dwh_pinterest__ad_conversion AS (
    SELECT
        conversion_id,
        conversion_name,
        conversion_category,
        insertion_timestamp
    FROM {{ ref('dwh_pinterest__ad_conversion') }}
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
    FROM dwh_pinterest__ad_conversion AS base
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
