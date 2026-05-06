{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "tiktok"],
        schema = "analytics",
        enabled = var('include_tiktok', false)
    )
}}

WITH

stg_tiktok__ad_conversion__age_gender AS (
    SELECT
        platform_attributes_id,
        age,
        gender,
        insertion_timestamp
    FROM {{ ref('stg_tiktok__ad_conversion__age_gender') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY platform_attributes_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_tiktok__ad_conversion__age_gender
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
