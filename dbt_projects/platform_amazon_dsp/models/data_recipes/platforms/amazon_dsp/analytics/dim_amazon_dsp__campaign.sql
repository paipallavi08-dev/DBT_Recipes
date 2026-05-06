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
        campaign_id,
        campaign_name,
        campaign_start_date,
        campaign_end_date,
        campaign_currency,
        campaign_budget,
        campaign_external_id,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__ad') }}
),

stg_amazon_dsp__adgroup__segment AS (
    SELECT
        '2_Segment' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        CAST(NULL AS STRING) AS campaign_currency,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS STRING) AS campaign_external_id,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__adgroup__segment') }}
),

stg_amazon_dsp__adgroup__device AS (
    SELECT
        '3_Device' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        CAST(NULL AS STRING) AS campaign_currency,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS STRING) AS campaign_external_id,
        insertion_timestamp
    FROM {{ ref('stg_amazon_dsp__adgroup__device') }}
),

stg_amazon_dsp__ad__supply_source AS (
    SELECT
        '4_Supply_Source' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        CAST(NULL AS STRING) AS campaign_currency,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS STRING) AS campaign_external_id,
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
        base.campaign_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "campaign_name",
            lookup_source_column = "campaign_name",
            table_alias = "friendly_names_lookup",
            target_column = "campaign_name"
        ) }}
        base.campaign_start_date,
        base.campaign_end_date,
        base.campaign_currency,
        base.campaign_budget,
        base.campaign_external_id,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "amazon_dsp"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
