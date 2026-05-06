{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "teads"],
        enabled = var('include_teads', false)
    )
}}

WITH stg_teads__ad AS (
    SELECT
        seat_id,
        seat_name,
        insertion_timestamp
    FROM {{ ref('stg_teads__ad') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY seat_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_teads__ad
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
