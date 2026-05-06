{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "microsoft_ads"],
        enabled = var('include_microsoft_ads', false)
    )
}}

WITH

stg_microsoft_ads__ad_conversion AS (
    SELECT
        exchange_id,
        exchange_name,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__ad_conversion') }}
),

stg_microsoft_ads__campaign_conversion AS (
    SELECT
        exchange_id,
        exchange_name,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__campaign_conversion') }}
),

stg_microsoft_ads__keyword_conversion AS (
    SELECT
        exchange_id,
        exchange_name,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__keyword_conversion') }}
),

union_ctes AS (

    SELECT * FROM stg_microsoft_ads__ad_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__campaign_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__keyword_conversion

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY exchange_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM union_ctes
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
