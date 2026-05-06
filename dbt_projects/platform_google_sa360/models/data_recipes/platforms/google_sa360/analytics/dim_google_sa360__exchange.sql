{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH

stg_google_sa360__campaign_conversion AS (
    SELECT
        site_id,
        exchange_id,
        exchange_name,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__campaign_conversion') }}
),

stg_google_sa360__campaign AS (
    SELECT
        site_id,
        exchange_id,
        exchange_name,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__campaign') }}
),

union_ctes AS (

    SELECT * FROM stg_google_sa360__campaign_conversion
    UNION ALL
    SELECT * FROM stg_google_sa360__campaign

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY site_id, exchange_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM union_ctes
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
