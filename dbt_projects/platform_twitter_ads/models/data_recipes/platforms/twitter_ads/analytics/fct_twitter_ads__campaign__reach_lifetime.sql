{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "twitter_ads"],
        enabled = var('include_twitter_ads', false)
    )
}}

WITH stg_twitter_ads__campaign__reach_lifetime AS (
    SELECT * FROM {{ ref('stg_twitter_ads__campaign__reach_lifetime') }}
),

dedup_stg_twitter_ads__campaign__reach_lifetime AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                advertiser_id,
                campaign_id
            ORDER BY 1 DESC
        ) AS row_num
    FROM stg_twitter_ads__campaign__reach_lifetime
    QUALIFY row_num = 1
),

aggregated_twitter_ads__campaign_reach_lifetime AS (
    SELECT

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,

        -- Exposure Metrics
        reach,
        frequency,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_twitter_ads__campaign__reach_lifetime
)

SELECT * FROM aggregated_twitter_ads__campaign_reach_lifetime
