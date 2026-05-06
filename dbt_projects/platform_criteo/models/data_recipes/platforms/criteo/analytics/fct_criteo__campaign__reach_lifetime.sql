{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "criteo"],
        enabled = var('include_criteo', false)
    )
}}

WITH stg_criteo__campaign__reach_lifetime AS (
    SELECT * FROM {{ ref('stg_criteo__campaign__reach_lifetime') }}
),

dedup_stg_criteo__campaign__reach_lifetime AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                advertiser_id,
                campaign_id
            ORDER BY 1 DESC
        ) AS row_num
    FROM stg_criteo__campaign__reach_lifetime
    QUALIFY row_num = 1
),

aggregated_criteo__campaign_reach_lifetime AS (
    SELECT

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Exposure Metrics
        reach,
        CASE
            WHEN reach = 0 THEN 0
            ELSE impressions / reach
        END AS frequency,
        impressions,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_criteo__campaign__reach_lifetime
)

SELECT * FROM aggregated_criteo__campaign_reach_lifetime
