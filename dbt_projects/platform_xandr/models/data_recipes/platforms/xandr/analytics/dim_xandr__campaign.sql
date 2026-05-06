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
        insertion_order_id AS campaign_id,
        insertion_order_name AS campaign_name,
        insertion_timestamp
    FROM {{ ref('stg_xandr__ad_conversion__network') }}
),

stg_xandr__ad_conversion AS (
    SELECT
        insertion_order_id AS campaign_id,
        insertion_order_name AS campaign_name,
        insertion_timestamp
    FROM {{ ref('stg_xandr__ad_conversion') }}
),

stg_xandr__adgroup_conversion__device AS (
    SELECT
        insertion_order_id AS campaign_id,
        insertion_order_name AS campaign_name,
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
        base.campaign_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "campaign_name",
            lookup_source_column = "campaign_name",
            table_alias = "friendly_names_lookup",
            target_column = "campaign_name"
        ) }}
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "xandr"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
