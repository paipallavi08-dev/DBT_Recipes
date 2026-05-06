{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_dv360"],
        enabled = var('include_google_dv360', false)
    )
}}

WITH

stg_google_dv360__adgroup__audience AS (
    SELECT
        audience_id,
        audience_name,
        audience_type,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360__adgroup__audience') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY audience_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_google_dv360__adgroup__audience
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
