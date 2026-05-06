{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "apple_search_ads"],
        enabled = var('include_apple_search_ads', false)
    )
}}

WITH

stg_apple_search_ads__adgroup__device AS (
    SELECT
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_apple_search_ads__adgroup__device') }}
),

stg_apple_search_ads__keyword AS (
    SELECT
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_apple_search_ads__keyword') }}
),

union_ctes AS (

    SELECT * FROM stg_apple_search_ads__adgroup__device
    UNION ALL
    SELECT * FROM stg_apple_search_ads__keyword

),

transformations AS (
    SELECT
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
        platform = "apple_search_ads"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
