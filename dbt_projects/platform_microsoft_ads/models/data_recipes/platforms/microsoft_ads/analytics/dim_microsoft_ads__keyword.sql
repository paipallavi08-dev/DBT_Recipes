{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "microsoft_ads"],
        enabled = var('include_microsoft_ads', false)
    )
}}

WITH stg_microsoft_ads__keyword_conversion AS (
    SELECT
        keyword_id,
        keyword_name,
        keyword_status,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__keyword_conversion') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY keyword_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_microsoft_ads__keyword_conversion
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
