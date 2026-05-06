{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "facebook_ads"],
        enabled = var('include_facebook_ads', false)
    )
}}

WITH dwh_facebook_ads__ad_conversion__device AS (
    SELECT
        platform_attributes_id,
        publisher_platform,
        device_platform,
        platform_position,
        CAST(NULL AS STRING) AS age,
        CAST(NULL AS STRING) AS gender,
        insertion_timestamp
    FROM {{ ref('dwh_facebook_ads__ad_conversion__device') }}
),

dwh_facebook_ads__ad_conversion__age_gender AS (
    SELECT
        platform_attributes_id,
        CAST(NULL AS STRING) AS publisher_platform,
        CAST(NULL AS STRING) AS device_platform,
        CAST(NULL AS STRING) AS platform_position,
        age,
        gender,
        insertion_timestamp
    FROM {{ ref('dwh_facebook_ads__ad_conversion__age_gender') }}
),

union_ctes AS (

    SELECT * FROM dwh_facebook_ads__ad_conversion__device
    UNION ALL
    SELECT * FROM dwh_facebook_ads__ad_conversion__age_gender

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
