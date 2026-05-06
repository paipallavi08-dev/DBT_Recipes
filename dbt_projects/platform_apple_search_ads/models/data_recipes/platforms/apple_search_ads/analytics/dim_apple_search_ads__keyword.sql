{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "apple_search_ads"],
        enabled = var('include_apple_search_ads', false)
    )
}}

WITH

stg_apple_search_ads__keyword AS (
    SELECT
        keyword_id,
        keyword_name,
        keyword_status,
        keyword_match_type,
        insertion_timestamp
    FROM {{ ref('stg_apple_search_ads__keyword') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY keyword_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_apple_search_ads__keyword
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
