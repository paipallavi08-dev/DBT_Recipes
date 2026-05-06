{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "double_verify"],
        enabled = var('include_double_verify', false)
    )
}}

WITH stg_double_verify__adgroup__creative AS (
    SELECT
        creative_id,
        insertion_timestamp
    FROM {{ ref('stg_double_verify__ad') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY creative_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_double_verify__adgroup__creative
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num)
FROM dedup
