{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "xandr"],
        enabled = var('include_xandr', false)
    )
}}

WITH

stg_xandr__ad_conversion__network AS (
    SELECT
        'Network' AS granularity,
        conversion_id,
        conversion_name,
        insertion_timestamp
    FROM {{ ref('stg_xandr__ad_conversion__network') }}
),

stg_xandr__ad_conversion AS (
    SELECT
        'Advertiser' AS granularity,
        conversion_id,
        CAST(NULL AS STRING) AS conversion_name,
        insertion_timestamp
    FROM {{ ref('stg_xandr__ad_conversion') }}
),

stg_xandr__adgroup_conversion__device AS (
    SELECT
        'Device' AS granularity,
        conversion_id,
        CAST(NULL AS STRING) AS conversion_name,
        insertion_timestamp
    FROM {{ ref('stg_xandr__adgroup_conversion__device') }}
),

union_ctes AS (

    SELECT * FROM stg_xandr__ad_conversion__network
    UNION ALL
    SELECT * FROM stg_xandr__ad_conversion
    UNION ALL
    SELECT * FROM stg_xandr__adgroup_conversion__device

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
            ORDER BY insertion_timestamp DESC, granularity DESC -- Prioritise Network over others
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
