{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_dv360"],
        enabled = var('include_google_dv360', false)
    )
}}

WITH stg_google_dv360__ad_conversion AS (
    SELECT
        '1_Ad_Conversion' AS granularity,
        media_buy_id,
        media_buy_name,
        media_buy_format,
        media_buy_buying_type,
        media_buy_type,
        media_buy_budget,
        media_buy_start_date,
        media_buy_end_date,
        media_buy_status,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360__ad_conversion') }}
),

stg_google_dv360__adgroup__audience AS (
    SELECT
        '2_Adgroup_Audience' AS granularity,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_format,
        media_buy_buying_type,
        CAST(NULL AS STRING) AS media_buy_type,
        CAST(NULL AS NUMERIC) AS media_buy_budget,
        media_buy_start_date,
        media_buy_end_date,
        CAST(NULL AS STRING) AS media_buy_status,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360__adgroup__audience') }}
),

union_ctes AS (
    SELECT * FROM stg_google_dv360__ad_conversion
    UNION ALL
    SELECT * FROM stg_google_dv360__adgroup__audience
),

transformations AS (
    SELECT
        base.granularity,
        base.media_buy_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "media_buy_name",
            lookup_source_column = "media_buy_name",
            table_alias = "friendly_names_lookup",
            target_column = "media_buy_name"
        ) }}
        base.media_buy_format,
        base.media_buy_buying_type,
        base.media_buy_type,
        base.media_buy_budget,
        base.media_buy_start_date,
        base.media_buy_end_date,
        base.media_buy_status,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "google_dv360"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY granularity ASC, insertion_timestamp DESC -- Prioritise Ad Conversion over Adgroup Audience.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
