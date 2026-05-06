{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH stg_google_cm360__ad AS (
    SELECT
        site_id,
        site_name,
        site_keyname,
        site_directory,
        site_directory_id,
        insertion_timestamp
    FROM {{ ref('stg_google_cm360__ad') }}
),

stg_google_cm360__ad_conversion AS (
    SELECT
        site_id,
        site_name,
        site_keyname,
        site_directory,
        site_directory_id,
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
        base.site_id,
        {{ platform_data_mapping.apply_data_hygiene_fields(
            lookup_dimension = "site_name",
            lookup_source_column = "site_name",
            table_alias = "hygiene_lookup",
            target_column = "site_name"
        ) }}
        base.site_keyname,
        base.site_directory,
        base.site_directory_id,
        base.insertion_timestamp
    FROM union_ctes AS base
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
