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
        creative_id,
        creative_name,
        creative_size,
        insertion_timestamp
    FROM {{ ref('stg_xandr__ad_conversion__network') }}
),

stg_xandr__ad_conversion AS (
    SELECT
        creative_id,
        creative_name,
        creative_size,
        insertion_timestamp
    FROM {{ ref('stg_xandr__ad_conversion') }}
),

union_ctes AS (

    SELECT * FROM stg_xandr__ad_conversion__network
    UNION ALL
    SELECT * FROM stg_xandr__ad_conversion

),

transformations AS (
    SELECT
        base.creative_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "creative_name",
            lookup_source_column = "creative_name",
            table_alias = "friendly_names_lookup",
            target_column = "creative_name"
        ) }}
        base.creative_size,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "xandr"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY creative_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
