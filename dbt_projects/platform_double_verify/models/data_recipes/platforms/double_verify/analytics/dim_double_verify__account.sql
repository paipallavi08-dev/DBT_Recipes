{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "double_verify"],
        enabled = var('include_double_verify', false)
    )
}}

WITH stg_double_verify__youtube AS (
    SELECT
        account_id,
        account_name,
        insertion_timestamp
    FROM {{ ref('stg_double_verify__adgroup__youtube') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY account_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_double_verify__youtube
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num)
FROM dedup
