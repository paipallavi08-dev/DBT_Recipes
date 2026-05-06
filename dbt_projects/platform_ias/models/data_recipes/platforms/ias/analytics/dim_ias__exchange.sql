{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "ias"],
        enabled = var('include_ias', false)
    )
}}

WITH stg_ias__adgroup__verification AS (
    SELECT
        exchange_id,
        exchange_name,
        insertion_timestamp
    FROM {{ ref('stg_ias__adgroup__verification') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY exchange_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_ias__adgroup__verification
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
