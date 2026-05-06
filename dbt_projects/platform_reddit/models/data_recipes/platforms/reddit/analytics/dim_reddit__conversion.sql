{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "reddit"],
        schema = 'analytics',
        enabled = var('include_reddit', false)
    )
}}

WITH

dwh_reddit__ad_conversion AS (
    SELECT
        conversion_id,
        conversion_name,
        conversion_category,
        insertion_timestamp
    FROM {{ ref('dwh_reddit__ad_conversion') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY conversion_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM dwh_reddit__ad_conversion
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
