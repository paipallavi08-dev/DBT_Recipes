{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "microsoft_ads"],
        enabled = var('include_microsoft_ads', false)
    )
}}

WITH
microsoft_ads__age_and_gender AS (
    SELECT
        platform_attributes_id,
        age,
        gender,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__adgroup__age_gender') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY platform_attributes_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM microsoft_ads__age_and_gender
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
