{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "twitter_ads"],
        enabled = var('include_twitter_ads', false)
    )
}}

WITH stg_twitter_ads__ad__age AS (
    SELECT
        platform_attributes_id,
        age,
        CAST(NULL AS STRING) AS gender,
        insertion_timestamp
    FROM {{ ref('stg_twitter_ads__ad__age') }}
),

stg_twitter_ads__ad__gender AS (
    SELECT
        platform_attributes_id,
        CAST(NULL AS STRING) AS age,
        gender,
        insertion_timestamp
    FROM {{ ref('stg_twitter_ads__ad__gender') }}
),

union_ctes AS (

    SELECT * FROM stg_twitter_ads__ad__age
    UNION ALL
    SELECT * FROM stg_twitter_ads__ad__gender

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
