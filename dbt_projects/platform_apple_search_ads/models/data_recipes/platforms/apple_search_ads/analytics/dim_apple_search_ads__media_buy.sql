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
        media_buy_id,
        media_buy_name,
        media_buy_start_date,
        media_buy_end_date,
        media_buy_status,
        media_buy_targeting_age,
        media_buy_targeting_gender,
        media_buy_targeting_device,
        media_buy_targeting_country,
        media_buy_targeting_location,
        insertion_timestamp
    FROM {{ ref('stg_apple_search_ads__adgroup__device') }}
),

stg_apple_search_ads__keyword AS (
    SELECT
        media_buy_id,
        media_buy_name,
        media_buy_start_date,
        media_buy_end_date,
        media_buy_status,
        media_buy_targeting_age,
        media_buy_targeting_gender,
        media_buy_targeting_device,
        media_buy_targeting_country,
        media_buy_targeting_location,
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
        base.media_buy_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "media_buy_name",
            lookup_source_column = "media_buy_name",
            table_alias = "friendly_names_lookup",
            target_column = "media_buy_name"
        ) }}
        base.media_buy_start_date,
        base.media_buy_end_date,
        base.media_buy_status,
        base.media_buy_targeting_age,
        base.media_buy_targeting_gender,
        base.media_buy_targeting_device,
        {{ platform_data_mapping.apply_data_hygiene_fields(
            lookup_dimension = "media_buy_targeting_country",
            lookup_source_column = "media_buy_targeting_country",
            table_alias = "hygiene_lookup",
            target_column = "media_buy_targeting_country"
        ) }}
        base.media_buy_targeting_location,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "apple_search_ads"
    ) }}
    {{ platform_data_mapping.apply_data_hygiene_join(
        lookup_dimension = "media_buy_targeting_country",
        lookup_source_column = "media_buy_targeting_country",
        table_alias = "hygiene_lookup"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
