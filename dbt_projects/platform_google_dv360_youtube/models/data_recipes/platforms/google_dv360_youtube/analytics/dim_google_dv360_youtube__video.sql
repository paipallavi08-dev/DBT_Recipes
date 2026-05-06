{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "google_dv360_youtube"],
        schema = 'analytics',
        enabled = var('include_google_dv360_youtube', false)
    )
}}

WITH stg_google_dv360_youtube__adgroup__video AS (
    SELECT
        video_id,
        video_title,
        video_group_id,
        video_group_title,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360_youtube__adgroup__video') }}
),

stg_google_dv360_youtube__adgroup__conversion AS (
    SELECT
        video_id,
        video_title,
        video_group_id,
        video_group_title,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360_youtube__adgroup__conversion') }}
),

union_ctes AS (

    SELECT * FROM stg_google_dv360_youtube__adgroup__video
    UNION ALL
    SELECT * FROM stg_google_dv360_youtube__adgroup__conversion

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY video_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM union_ctes
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
