{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH

stg_google_ads__adgroup__audience AS (
    SELECT
        audience_id,
        audience_type,
        audience_name,
        insertion_timestamp
    FROM {{ ref('stg_google_ads__adgroup__audience') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY audience_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_google_ads__adgroup__audience
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
