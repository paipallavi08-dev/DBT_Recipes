{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_dv360"],
        enabled = var('include_google_dv360', false)
    )
}}

WITH

stg_google_dv360__ad_conversion AS (
    SELECT
        exchange_id,
        exchange_name,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360__ad_conversion') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY exchange_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_google_dv360__ad_conversion
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
