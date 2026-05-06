{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "ttd"],
        enabled = var('include_ttd', false)
    )
}}

WITH dwh_ttd__ad AS (
    SELECT
        media_buy_id,
        media_buy_name,
        media_buy_format,
        media_buy_type,
        insertion_timestamp
    FROM {{ ref('dwh_ttd__ad') }}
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
        base.media_buy_format,
        base.media_buy_type,
        base.insertion_timestamp
    FROM dwh_ttd__ad AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "ttd"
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
