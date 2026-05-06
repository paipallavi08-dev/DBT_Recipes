{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "adform"],
        enabled = var('include_adform', false)
    )
}}

WITH stg_adform__ad AS (
    SELECT
        site_id,
        site_name,
        insertion_timestamp
    FROM {{ ref('stg_adform__ad') }}
),

stg_adform__ad_conversion AS (
    SELECT
        site_id,
        site_name,
        insertion_timestamp
    FROM {{ ref('stg_adform__ad_conversion') }}
),

stg_adform__ad__video_viewability AS (
    SELECT
        site_id,
        site_name,
        insertion_timestamp
    FROM {{ ref('stg_adform__ad__video_viewability') }}
),

union_ctes AS (

    SELECT * FROM stg_adform__ad
    UNION ALL
    SELECT * FROM stg_adform__ad_conversion
    UNION ALL
    SELECT * FROM stg_adform__ad__video_viewability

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
