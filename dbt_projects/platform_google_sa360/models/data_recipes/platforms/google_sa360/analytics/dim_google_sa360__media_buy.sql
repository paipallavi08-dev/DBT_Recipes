{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH

stg_google_sa360__keyword AS (
    SELECT
        '3_Keyword' AS granularity,
        site_id,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__keyword') }}
),

stg_google_sa360__adgroup AS (
    SELECT
        '2_Media_Buy' AS granularity,
        site_id,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__adgroup') }}
),

stg_google_sa360__adgroup_conversion AS (
    SELECT
        '1_Media_Buy_Conversion' AS granularity,
        site_id,
        media_buy_id,
        media_buy_name,
        media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__adgroup_conversion') }}
),

stg_google_sa360__ad AS (
    SELECT
        '4_Creative' AS granularity,
        site_id,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__ad') }}
),

stg_google_sa360__ad_conversion AS (
    SELECT
        '5_Creative_Conversion' AS granularity,
        site_id,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__ad_conversion') }}
),

stg_google_sa360__adgroup__age AS (
    SELECT
        '6_Age Demographics' AS granularity,
        CAST(NULL AS STRING) AS site_id,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__adgroup__age') }}
),

stg_google_sa360__adgroup__gender AS (
    SELECT
        '7_Gender Demographics' AS granularity,
        CAST(NULL AS STRING) AS site_id,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__adgroup__gender') }}
),

union_ctes AS (

    SELECT * FROM stg_google_sa360__keyword
    UNION ALL
    SELECT * FROM stg_google_sa360__adgroup
    UNION ALL
    SELECT * FROM stg_google_sa360__adgroup_conversion
    UNION ALL
    SELECT * FROM stg_google_sa360__ad
    UNION ALL
    SELECT * FROM stg_google_sa360__ad_conversion
    UNION ALL
    SELECT * FROM stg_google_sa360__adgroup__age
    UNION ALL
    SELECT * FROM stg_google_sa360__adgroup__gender

),

transformations AS (
    SELECT
        base.granularity,
        base.site_id,
        base.media_buy_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "media_buy_name",
            lookup_source_column = "media_buy_name",
            table_alias = "friendly_names_lookup",
            target_column = "media_buy_name"
        ) }}
        base.media_buy_type,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "google_sa360"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY site_id, media_buy_id
            ORDER BY granularity ASC, insertion_timestamp DESC  -- Prioritise Adgroup Conv over others.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
