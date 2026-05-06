{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "site_serve", "ssi_standard"],
        schema = 'analytics',
        enabled = var('include_site_serve', false)
    )
}}

WITH

dwh_site_serve__standard__ad AS (
    SELECT
        creative_id,
        creative_name,
        creative_size,
        insertion_timestamp
    FROM {{ ref('dwh_site_serve__standard__ad') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY creative_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM dwh_site_serve__standard__ad
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
