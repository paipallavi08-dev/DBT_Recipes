{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "adglow"],
        enabled = var('include_adglow', false)
    )
}}

WITH

stg_adglow__campaign AS (
    SELECT
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_adglow__campaign') }}
),

stg_adglow__metrics AS (
    SELECT
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_adglow__metrics') }}
),

union_ctes AS (

    SELECT * FROM stg_adglow__campaign
    UNION ALL
    SELECT * FROM stg_adglow__metrics

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM union_ctes
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
