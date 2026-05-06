{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH stg_google_cm360__campaign__reach_lifetime AS (
    SELECT * FROM {{ ref('stg_google_cm360__campaign__reach_lifetime') }}
),

dedup_stg_google_cm360__campaign__reach_lifetime AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                advertiser_id,
                campaign_id
            ORDER BY 1 DESC
        ) AS row_num
    FROM stg_google_cm360__campaign__reach_lifetime
    QUALIFY row_num = 1
),

aggregated_google_cm360__campaign_reach_lifetime AS (
    SELECT

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Exposure Metrics
        reach,
        frequency,
        impressions,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_google_cm360__campaign__reach_lifetime
)

SELECT * FROM aggregated_google_cm360__campaign_reach_lifetime
