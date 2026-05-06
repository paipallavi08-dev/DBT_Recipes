{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "apple_search_ads"],
        enabled = var('include_apple_search_ads', false)
    )
}}

WITH

stg_apple_search_ads__ad AS (
    SELECT
        creative_id,
        creative_name,
        creative_serving_state,
        creative_type,
        insertion_timestamp
    FROM {{ ref('stg_apple_search_ads__ad') }}
),

transformations AS (
    SELECT
        base.creative_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "creative_name",
            lookup_source_column = "creative_name",
            table_alias = "friendly_names_lookup",
            target_column = "creative_name"
        ) }}
        base.creative_serving_state,
        base.creative_type,
        base.insertion_timestamp
    FROM stg_apple_search_ads__ad AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "apple_search_ads"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY creative_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
