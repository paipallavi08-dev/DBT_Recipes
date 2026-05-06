{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "double_verify"],
        enabled = var('include_double_verify', false)
    )
}}

WITH

stg_double_verify__adgroup AS (
    SELECT
        'Ads' AS source,
        media_buy_id,
        media_buy_name,
        media_buy_size,
        media_property,
        media_type,
        insertion_timestamp
    FROM {{ ref('stg_double_verify__ad') }}
),

stg_double_verify__youtube AS (
    SELECT
        'YouTube' AS source,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_size,
        CAST(NULL AS STRING) AS media_property,
        media_type,
        insertion_timestamp
    FROM {{ ref('stg_double_verify__adgroup__youtube') }}
),

union_ctes AS (
    SELECT * FROM stg_double_verify__adgroup
    UNION ALL
    SELECT * FROM stg_double_verify__youtube
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY insertion_timestamp DESC, source ASC
        ) AS row_num
    FROM union_ctes
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, source)
FROM dedup
