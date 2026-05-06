{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "pinterest"],
        schema = 'analytics',
        enabled = var('include_pinterest', false)
    )
}}

WITH dwh_pinterest__ad AS (
    SELECT
        creative_id,
        creative_name,
        creative_type,
        creative_click_url,
        creative_status,
        insertion_timestamp
    FROM {{ ref('dwh_pinterest__ad') }}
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
        base.creative_type,
        base.creative_click_url,
        base.creative_status,
        base.insertion_timestamp
    FROM dwh_pinterest__ad AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "pinterest"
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
