{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads_youtube"],
        enabled = var('include_google_ads_youtube', false)
    )
}}

WITH stg_google_ads_youtube__adgroup__age AS (
    SELECT
        platform_attributes_id,
        age,
        CAST(NULL AS STRING) AS gender,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__adgroup__age') }}
),

stg_google_ads_youtube__adgroup__gender AS (
    SELECT
        platform_attributes_id,
        CAST(NULL AS STRING) AS age,
        gender,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__adgroup__gender') }}
),

union_ctes AS (

    SELECT * FROM stg_google_ads_youtube__adgroup__age
    UNION ALL
    SELECT * FROM stg_google_ads_youtube__adgroup__gender

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY platform_attributes_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM union_ctes
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
