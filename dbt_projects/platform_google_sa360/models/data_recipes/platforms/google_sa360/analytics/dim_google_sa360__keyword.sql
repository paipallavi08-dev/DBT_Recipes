{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH

stg_google_sa360__keyword AS (
    SELECT
        site_id,
        keyword_id,
        keyword_name,
        keyword_status,
        keyword_final_urls,
        keyword_match_type,
        keyword_quality_score,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__keyword') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY site_id, keyword_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_google_sa360__keyword
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
