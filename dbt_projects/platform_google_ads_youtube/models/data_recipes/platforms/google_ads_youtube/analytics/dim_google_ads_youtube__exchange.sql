{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads_youtube"],
        enabled = var('include_google_ads_youtube', false)
    )
}}

WITH

stg_google_ads_youtube__ad_video AS (
    SELECT
        exchange_id,
        exchange_name,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__ad_video') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY exchange_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_google_ads_youtube__ad_video
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
