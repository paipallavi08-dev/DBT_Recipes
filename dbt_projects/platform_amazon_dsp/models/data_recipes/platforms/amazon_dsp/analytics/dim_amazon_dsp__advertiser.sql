{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "amazon_dsp"],
        enabled = var('include_amazon_dsp', false)
    )
}}

WITH

stg_amazon_dsp__ad AS (
    SELECT
        '1_Ad' AS granularity,
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__ad') }}
),

stg_amazon_dsp__adgroup__segment AS (
    SELECT
        '2_Segment' AS granularity,
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__adgroup__segment') }}
),

stg_amazon_dsp__adgroup__device AS (
    SELECT
        '3_Device' AS granularity,
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__adgroup__device') }}
),

stg_amazon_dsp__ad__supply_source AS (
    SELECT
        '4_Supply_Source' AS granularity,
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__ad__supply_source') }}
),


union_ctes AS (

    SELECT * FROM stg_amazon_dsp__ad
    UNION ALL
    SELECT * FROM stg_amazon_dsp__adgroup__segment
    UNION ALL
    SELECT * FROM stg_amazon_dsp__adgroup__device
    UNION ALL
    SELECT * FROM stg_amazon_dsp__ad__supply_source

),

transformations AS (
    SELECT
        base.granularity,
        base.advertiser_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "advertiser_name",
            lookup_source_column = "advertiser_name",
            table_alias = "friendly_names_lookup",
            target_column = "advertiser_name"
        ) }}
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "advertiser_name",
        lookup_source_column = "advertiser_name",
        table_alias = "friendly_names_lookup",
        platform = "amazon_dsp"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
