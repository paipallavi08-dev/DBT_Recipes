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
        campaign_id,
        campaign_name,
        campaign_status,
        campaign_start_date,
        campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_adglow__campaign') }}
),

stg_adglow__metrics AS (
    SELECT
        campaign_id,
        CAST(NULL AS STRING) AS campaign_name,
        CAST(NULL AS STRING) AS campaign_status,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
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
            PARTITION BY campaign_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM union_ctes
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
