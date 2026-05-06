{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "adglow"],
        enabled = var('include_adglow', false)
    )
}}

WITH

stg_adglow__ad_dim AS (
    SELECT
        creative_id,
        creative_name,
        insertion_timestamp
    FROM {{ ref('stg_adglow__metrics') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY creative_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_adglow__ad_dim
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
