{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "ias"],
        enabled = var('include_ias', false)
    )
}}

WITH stg_ias__ad__fb_viewability AS (
    SELECT
        meta_campaign_id,
        meta_campaign_name,
        insertion_timestamp
    FROM {{ ref('stg_ias__ad__fb_viewability') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY meta_campaign_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_ias__ad__fb_viewability
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
