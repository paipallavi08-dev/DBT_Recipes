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
        line_item_id AS media_buy_id,
        line_item_name AS media_buy_name,
        line_item_bid_type AS media_buy_bid_type,
        line_item_imp_type AS media_buy_imp_type,
        media_type AS media_buy_type,
        line_item_status AS media_buy_status,
        insertion_timestamp
    FROM {{ ref('stg_xandr__ad_conversion__network') }}
),

stg_xandr__ad_conversion AS (
    SELECT
        'Advertiser' AS granularity,
        line_item_id AS media_buy_id,
        line_item_name AS media_buy_name,
        line_item_bid_type AS media_buy_bid_type,
        line_item_imp_type AS media_buy_imp_type,
        media_type AS media_buy_type,
        CAST(NULL AS STRING) AS media_buy_status,
        insertion_timestamp
    FROM {{ ref('stg_xandr__ad_conversion') }}
),

stg_xandr__adgroup_conversion__device AS (
    SELECT
        'Device' AS granularity,
        line_item_id AS media_buy_id,
        line_item_name AS media_buy_name,
        line_item_bid_type AS media_buy_bid_type,
        line_item_imp_type AS media_buy_imp_type,
        media_type AS media_buy_type,
        CAST(NULL AS STRING) AS media_buy_status,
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
        base.media_buy_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "media_buy_name",
            lookup_source_column = "media_buy_name",
            table_alias = "friendly_names_lookup",
            target_column = "media_buy_name"
        ) }}
        base.media_buy_bid_type,
        base.media_buy_imp_type,
        base.media_buy_type,
        base.media_buy_status,
        base.granularity,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "xandr"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY granularity DESC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
