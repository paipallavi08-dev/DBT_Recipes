{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH stg_google_cm360__ad_conversion AS (
    SELECT
        conversion_id,
        conversion_name,
        conversion_category,
        conversion_category_id,
        insertion_timestamp
    FROM {{ ref('stg_google_cm360__ad_conversion') }}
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
        base.conversion_category_id,
        base.insertion_timestamp
    FROM stg_google_cm360__ad_conversion AS base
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
