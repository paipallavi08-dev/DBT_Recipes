{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "ias"],
        enabled = var('include_ias', false)
    )
}}

WITH

stg_ias__adgroup__verification AS (
    SELECT
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_format,
        insertion_timestamp
    FROM {{ ref('stg_ias__adgroup__verification') }}
),

stg_ias__ad__fb_viewability AS (
    SELECT
        media_buy_id,
        media_buy_name,
        media_buy_format,
        insertion_timestamp
    FROM {{ ref('stg_ias__ad__fb_viewability') }}
),

union_ctes AS (

    SELECT * FROM stg_ias__adgroup__verification
    UNION ALL
    SELECT * FROM stg_ias__ad__fb_viewability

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
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "ias"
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
