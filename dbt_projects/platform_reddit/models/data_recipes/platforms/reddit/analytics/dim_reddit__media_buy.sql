{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "reddit"],
        schema = 'analytics',
        enabled = var('include_reddit', false)
    )
}}

WITH

stg_reddit__ad AS (
    SELECT
        media_buy_id,
        media_buy_name,
        media_buy_start_date,
        media_buy_end_date,
        media_buy_goal_value,
        insertion_timestamp
    FROM {{ ref('stg_reddit__ad') }}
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
        base.media_buy_goal_value,
        base.insertion_timestamp
    FROM stg_reddit__ad AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "reddit"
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
