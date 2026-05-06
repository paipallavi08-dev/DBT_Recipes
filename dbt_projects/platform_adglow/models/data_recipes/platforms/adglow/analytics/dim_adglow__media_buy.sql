{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "adglow"],
        enabled = var('include_adglow', false)
    )
}}

WITH

stg_adglow__adset_dim AS (
    SELECT
        media_buy_id,
        media_buy_name,
        insertion_timestamp
    FROM {{ ref('stg_adglow__metrics') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_adglow__adset_dim
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
