{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "xandr"],
        enabled = var('include_xandr', false)
    )
}}

WITH

stg_xandr__ad_conversion AS (
    SELECT
        deal_id,
        deal_name,
        insertion_timestamp
    FROM {{ ref('stg_xandr__ad_conversion') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY deal_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_xandr__ad_conversion
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
