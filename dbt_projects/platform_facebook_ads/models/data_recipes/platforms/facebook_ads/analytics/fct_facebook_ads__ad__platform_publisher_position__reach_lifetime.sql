{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{{
    config(
        schema = "analytics",
        tags = ["analytics", "facebook_ads"],
        enabled = var('include_facebook_ads', false)
    )
}}
WITH stg_facebook_ads__ad__platform_publisher_position__reach_lifetime AS (
    SELECT * FROM {{ ref('stg_facebook_ads__ad__platform_publisher_position__reach_lifetime') }}
),

dedup_stg_facebook_ads__ad__platform_publisher_position__reach_lifetime AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                advertiser_id,
                campaign_id,
                media_buy_id,
                creative_id,
                publisher_platform,
                platform_position
            ORDER BY 1 DESC
        ) AS row_num
    FROM stg_facebook_ads__ad__platform_publisher_position__reach_lifetime
    QUALIFY row_num = 1
),

aggregated_fct_facebook_ads__ad__platform_publisher_position__reach_lifetime AS (
    SELECT
        -- Advertiser
        advertiser_id,
        -- Campaign
        campaign_id,
        -- Media Buy
        media_buy_id,
        --Creative
        creative_id,
        --Platform
        publisher_platform,
        platform_position,
        -- Exposure Metrics
        reach,
        frequency,
        impressions,
        -- Metadata
        insertion_timestamp
    FROM dedup_stg_facebook_ads__ad__platform_publisher_position__reach_lifetime
)

SELECT * FROM aggregated_fct_facebook_ads__ad__platform_publisher_position__reach_lifetime
