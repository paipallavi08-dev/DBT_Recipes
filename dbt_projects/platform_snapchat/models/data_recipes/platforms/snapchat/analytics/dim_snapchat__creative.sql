{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "snapchat"],
        enabled = var('include_snapchat', false)
    )
}}

WITH

stg_snapchat__ad_dim AS (
    SELECT
        creative_id,
        creative_name,
        creative_type,
        creative_status,
        insertion_timestamp
    FROM {{ ref('stg_snapchat__ad_dim') }}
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
        base.creative_status,
        base.insertion_timestamp
    FROM stg_snapchat__ad_dim AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "snapchat"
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
