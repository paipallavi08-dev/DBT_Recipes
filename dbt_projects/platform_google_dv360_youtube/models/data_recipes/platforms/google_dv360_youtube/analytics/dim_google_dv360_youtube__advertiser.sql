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
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360_youtube__adgroup__video') }}
),

stg_google_dv360_youtube__adgroup__conversion AS (
    SELECT
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360_youtube__adgroup__conversion') }}
),

stg_google_dv360_youtube__adgroup__age_gender AS (
    SELECT
        advertiser_id,
        advertiser_name,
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
        base.advertiser_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "advertiser_name",
            lookup_source_column = "advertiser_name",
            table_alias = "friendly_names_lookup",
            target_column = "advertiser_name"
        ) }}
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "advertiser_name",
        lookup_source_column = "advertiser_name",
        table_alias = "friendly_names_lookup",
        platform = "google_dv360_youtube"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
