{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH
google_ads__ad_group__age AS (
    SELECT
        platform_attributes_id,
        age,
        CAST(NULL AS STRING) AS gender,
        insertion_timestamp
    FROM {{ ref('stg_google_ads__adgroup__age') }}
),

google_ads__ad_group__gender AS (
    SELECT
        platform_attributes_id,
        CAST(NULL AS STRING) AS age,
        gender,
        insertion_timestamp
    FROM {{ ref('stg_google_ads__adgroup__gender') }}
),

union_ctes AS (
    SELECT * FROM google_ads__ad_group__age
    UNION ALL
    SELECT * FROM google_ads__ad_group__gender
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
