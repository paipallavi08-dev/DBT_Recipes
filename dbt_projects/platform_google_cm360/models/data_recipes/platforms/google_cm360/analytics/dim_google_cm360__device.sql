{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH

stg_google_cm360__ad AS (
    SELECT
        device_id,
        device_category,
        insertion_timestamp
    FROM {{ ref('stg_google_cm360__ad') }}
),

stg_google_cm360__ad_conversion AS (
    SELECT
        device_id,
        device_category,
        insertion_timestamp
    FROM {{ ref('stg_google_cm360__ad_conversion') }}
),

union_ctes AS (

    SELECT * FROM stg_google_cm360__ad
    UNION ALL
    SELECT * FROM stg_google_cm360__ad_conversion

),

transformations AS (
    SELECT
        base.device_id,
        {{ platform_data_mapping.apply_data_hygiene_fields(
            lookup_dimension = "device_category",
            lookup_source_column = "device_category",
            table_alias = "hygiene_lookup",
            target_column = "device_category"
        ) }}
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_data_hygiene_join(
        lookup_dimension = "device_category",
        lookup_source_column = "device_category",
        table_alias = "hygiene_lookup"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY device_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
