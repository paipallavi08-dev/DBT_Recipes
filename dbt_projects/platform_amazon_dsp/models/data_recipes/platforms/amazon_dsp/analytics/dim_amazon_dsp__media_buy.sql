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
        media_buy_id,
        media_buy_name,
        media_buy_start_date,
        media_buy_end_date,
        media_buy_budget,
        media_buy_external_id,
        media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__ad') }}
),

stg_amazon_dsp__adgroup__segment AS (
    SELECT
        '2_Segment' AS granularity,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS DATE) AS media_buy_start_date,
        CAST(NULL AS DATE) AS media_buy_end_date,
        CAST(NULL AS NUMERIC) AS media_buy_budget,
        CAST(NULL AS STRING) AS media_buy_external_id,
        CAST(NULL AS STRING) AS media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__adgroup__segment') }}
),

stg_amazon_dsp__adgroup__device AS (
    SELECT
        '3_Device' AS granularity,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS DATE) AS media_buy_start_date,
        CAST(NULL AS DATE) AS media_buy_end_date,
        CAST(NULL AS NUMERIC) AS media_buy_budget,
        CAST(NULL AS STRING) AS media_buy_external_id,
        CAST(NULL AS STRING) AS media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__adgroup__device') }}
),

stg_amazon_dsp__ad__supply_source AS (
    SELECT
        '4_Supply_Source' AS granularity,
        media_buy_id,
        media_buy_name,
        media_buy_start_date,
        media_buy_end_date,
        media_buy_budget,
        media_buy_external_id,
        CAST(NULL AS STRING) AS media_buy_type,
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
        base.media_buy_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "media_buy_name",
            lookup_source_column = "media_buy_name",
            table_alias = "friendly_names_lookup",
            target_column = "media_buy_name"
        ) }}
        base.media_buy_start_date,
        base.media_buy_end_date,
        base.media_buy_budget,
        base.media_buy_external_id,
        base.media_buy_type,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "amazon_dsp"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
