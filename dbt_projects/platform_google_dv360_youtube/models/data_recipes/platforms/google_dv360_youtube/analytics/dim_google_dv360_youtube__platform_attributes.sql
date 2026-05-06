{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "google_dv360_youtube"],
        schema = "analytics",
        enabled = var('include_google_dv360_youtube', false)
    )
}}

WITH

stg_google_dv360_youtube__adgroup__age_gender AS (
    SELECT
        platform_attributes_id,
        age,
        gender,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360_youtube__adgroup__age_gender') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY platform_attributes_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_google_dv360_youtube__adgroup__age_gender
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
