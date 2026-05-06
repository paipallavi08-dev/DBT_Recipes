{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "sklik"],
        enabled = var('include_sklik', false)
    )
}}

WITH

stg_sklik__ad AS (
    SELECT
        '3_Creative' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_type,
        insertion_timestamp
    FROM {{ ref('stg_sklik__ad') }}
),

stg_sklik__adgroup AS (
    SELECT
        '2_Media_Buy' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_type,
        insertion_timestamp
    FROM {{ ref('stg_sklik__adgroup') }}
),

stg_sklik__campaign AS (
    SELECT
        '1_Campaign' AS granularity,
        campaign_id,
        campaign_name,
        campaign_type,
        insertion_timestamp
    FROM {{ ref('stg_sklik__campaign') }}
),

union_ctes AS (

    SELECT * FROM stg_sklik__ad
    UNION ALL
    SELECT * FROM stg_sklik__adgroup
    UNION ALL
    SELECT * FROM stg_sklik__campaign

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
        base.campaign_type,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "sklik"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY granularity ASC, insertion_timestamp DESC   -- Prioritise Campaign over Media Buy and Creative.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
