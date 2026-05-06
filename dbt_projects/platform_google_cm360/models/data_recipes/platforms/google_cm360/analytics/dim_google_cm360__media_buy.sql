{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH stg_google_cm360__ad AS (
    SELECT
        '1_Creative' AS granularity,
        media_buy_id,
        placement_external_id AS media_buy_external_id,
        media_buy_name,
        media_buy_package_id,
        media_buy_package_name,
        costs_booked AS media_buy_budget,
        insertion_timestamp
    FROM {{ ref('stg_google_cm360__ad') }}
),

stg_google_cm360__ad_conversion AS (
    SELECT
        '2_Creative_Conversion' AS granularity,
        media_buy_id,
        placement_external_id AS media_buy_external_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_package_id,
        CAST(NULL AS STRING) AS media_buy_package_name,
        CAST(NULL AS NUMERIC) AS media_buy_budget,
        insertion_timestamp
    FROM {{ ref('stg_google_cm360__ad_conversion') }}
),

union_ctes AS (

    SELECT * FROM stg_google_cm360__ad
    UNION ALL
    SELECT * FROM stg_google_cm360__ad_conversion

),

transformations AS (
    SELECT
        base.granularity,
        base.media_buy_id,
        base.media_buy_external_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "media_buy_name",
            lookup_source_column = "media_buy_name",
            table_alias = "friendly_names_lookup",
            target_column = "media_buy_name"
        ) }}
        base.media_buy_package_id,
        base.media_buy_package_name,
        base.media_buy_budget,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "google_cm360"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
