{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "amazon_dsp"],
        enabled = var('include_amazon_dsp', false)
    )
}}

WITH stg_amazon_dsp__ad AS (
    SELECT
        '1_Ad' AS granularity,
        creative_id,
        creative_name,
        creative_size,
        creative_type,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__ad') }}
),

stg_amazon_dsp__ad__supply_source AS (
    SELECT
        '2_Supply_Source' AS granularity,
        creative_id,
        creative_name,
        creative_size,
        creative_type,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__ad__supply_source') }}
),


union_ctes AS (

    SELECT * FROM stg_amazon_dsp__ad
    UNION ALL
    SELECT * FROM stg_amazon_dsp__ad__supply_source

),

transformations AS (
    SELECT
        base.granularity,
        base.creative_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "creative_name",
            lookup_source_column = "creative_name",
            table_alias = "friendly_names_lookup",
            target_column = "creative_name"
        ) }}
        base.creative_size,
        base.creative_type,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "amazon_dsp"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY creative_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
