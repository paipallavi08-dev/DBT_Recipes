{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH

stg_google_ads__ad_dim AS (
    SELECT
        exchange_id,
        exchange_name,
        insertion_timestamp
    FROM {{ ref('stg_google_ads__ad_dim') }}
),

stg_google_ads__campaign_dim AS (
    SELECT
        exchange_id,
        exchange_name,
        insertion_timestamp
    FROM {{ ref('stg_google_ads__campaign_dim') }}
),

union_ctes AS (

    SELECT * FROM stg_google_ads__ad_dim
    UNION ALL
    SELECT * FROM stg_google_ads__campaign_dim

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
