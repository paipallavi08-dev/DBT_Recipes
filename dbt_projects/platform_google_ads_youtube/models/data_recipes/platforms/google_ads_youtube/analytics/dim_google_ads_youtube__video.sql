{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "google_ads_youtube"],
        schema = 'analytics',
        enabled = var('include_google_ads_youtube', false)
    )
}}

WITH google_ads_youtube__ad_video AS (
    SELECT
        video_id,
        video_title,
        video_channel_id,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__ad_video') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY video_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM google_ads_youtube__ad_video
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
