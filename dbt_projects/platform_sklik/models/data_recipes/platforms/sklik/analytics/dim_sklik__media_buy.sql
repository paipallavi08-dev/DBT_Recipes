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
        '2_Creative' AS granularity,
        media_buy_id,
        media_buy_name,
        insertion_timestamp
    FROM {{ ref('stg_sklik__ad') }}
),

stg_sklik__adgroup AS (
    SELECT
        '1_Media_Buy' AS granularity,
        media_buy_id,
        media_buy_name,
        insertion_timestamp
    FROM {{ ref('stg_sklik__adgroup') }}
),

union_ctes AS (

    SELECT * FROM stg_sklik__ad
    UNION ALL
    SELECT * FROM stg_sklik__adgroup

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
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "sklik"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY granularity ASC, insertion_timestamp DESC   -- Prioritise Media Buy over Creative.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
