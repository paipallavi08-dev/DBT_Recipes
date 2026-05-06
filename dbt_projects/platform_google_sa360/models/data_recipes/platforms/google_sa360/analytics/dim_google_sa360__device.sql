{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH

stg_google_sa360__ad AS (
    SELECT
        site_id,
        device_id,
        device_category,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__ad') }}
),

stg_google_sa360__adgroup AS (
    SELECT
        site_id,
        device_id,
        device_category,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__adgroup') }}
),

stg_google_sa360__campaign AS (
    SELECT
        site_id,
        device_id,
        device_category,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__campaign') }}
),

stg_google_sa360__keyword AS (
    SELECT
        site_id,
        device_id,
        device_category,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__keyword') }}
),

union_ctes AS (

    SELECT * FROM stg_google_sa360__ad
    UNION ALL
    SELECT * FROM stg_google_sa360__adgroup
    UNION ALL
    SELECT * FROM stg_google_sa360__campaign
    UNION ALL
    SELECT * FROM stg_google_sa360__keyword

),

transformations AS (
    SELECT
        base.site_id,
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
            PARTITION BY site_id, device_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
