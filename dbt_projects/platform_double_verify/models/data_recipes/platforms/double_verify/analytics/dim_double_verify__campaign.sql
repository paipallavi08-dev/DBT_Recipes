{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "double_verify"],
        enabled = var('include_double_verify', false)
    )
}}

WITH

stg_double_verify__adgroup AS (
    SELECT
        'Ads' AS source,
        campaign_id,
        campaign_name,
        insertion_timestamp
    FROM {{ ref('stg_double_verify__ad') }}
),

stg_double_verify__youtube_ad AS (
    SELECT
        'YouTube' AS source,
        campaign_id,
        campaign_name,
        insertion_timestamp
    FROM {{ ref('stg_double_verify__adgroup__youtube') }}
),

union_ctes AS (
    SELECT * FROM stg_double_verify__adgroup
    UNION ALL
    SELECT * FROM stg_double_verify__youtube_ad
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY insertion_timestamp DESC, source ASC
        ) AS row_num
    FROM union_ctes
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, source)
FROM dedup
