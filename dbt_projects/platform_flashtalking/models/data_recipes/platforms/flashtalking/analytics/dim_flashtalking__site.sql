{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "flashtalking"],
        enabled = var('include_flashtalking', false)
    )
}}

WITH stg_flashtalking__ad AS (
    SELECT
        site_id,
        site_name,
        insertion_timestamp
    FROM {{ ref('stg_flashtalking__ad') }}
),

transformations AS (
    SELECT
        base.site_id,
        {{ platform_data_mapping.apply_data_hygiene_fields(
            lookup_dimension = "site_name",
            lookup_source_column = "site_name",
            table_alias = "hygiene_lookup",
            target_column = "site_name"
        ) }}
        base.insertion_timestamp
    FROM stg_flashtalking__ad AS base
    {{ platform_data_mapping.apply_data_hygiene_join(
        lookup_dimension = "site_name",
        lookup_source_column = "site_name",
        table_alias = "hygiene_lookup"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY site_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
