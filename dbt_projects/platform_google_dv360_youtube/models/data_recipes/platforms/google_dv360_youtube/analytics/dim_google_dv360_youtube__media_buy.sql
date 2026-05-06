{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "google_dv360_youtube"],
        schema = 'analytics',
        enabled = var('include_google_dv360_youtube', false)
    )
}}

WITH stg_google_dv360_youtube__adgroup__video AS (
    SELECT
        '1_Adgroup_Video' AS granularity,
        media_buy_id,
        media_buy_name,
        media_buy_budget,
        media_buy_start_date,
        media_buy_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360_youtube__adgroup__video') }}
),

stg_google_dv360_youtube__adgroup__conversion AS (
    SELECT
        '2_Adgroup_Conversion' AS granularity,
        media_buy_id,
        media_buy_name,
        media_buy_budget,
        media_buy_start_date,
        media_buy_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360_youtube__adgroup__conversion') }}
),

stg_google_dv360_youtube__adgroup__age_gender AS (
    SELECT
        '3_Adgroup_Age_Gender' AS granularity,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS NUMERIC) AS media_buy_budget,
        CAST(NULL AS DATE) AS media_buy_start_date,
        CAST(NULL AS DATE) AS media_buy_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360_youtube__adgroup__age_gender') }}
),

union_ctes AS (

    SELECT * FROM stg_google_dv360_youtube__adgroup__video
    UNION ALL
    SELECT * FROM stg_google_dv360_youtube__adgroup__conversion
    UNION ALL
    SELECT * FROM stg_google_dv360_youtube__adgroup__age_gender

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
        base.media_buy_budget,
        base.media_buy_start_date,
        base.media_buy_end_date,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "google_dv360_youtube"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY granularity ASC, insertion_timestamp DESC -- Prioritise Adgroup Video & Conversion over Adgroup Age Gender.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
