{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "snapchat"],
        enabled = var('include_snapchat', false)
    )
}}

WITH stg_snapchat__advertiser_dim AS (
    SELECT
        advertiser_id,
        advertiser_name
    FROM {{ ref('stg_snapchat__advertiser_dim') }}
),

stg_snapchat__campaign_dim AS (
    SELECT
        advertiser_id,
        campaign_id,
        campaign_name
    FROM {{ ref('stg_snapchat__campaign_dim') }}
),

stg_snapchat__adgroup_dim AS (
    SELECT
        campaign_id,
        media_buy_id,
        media_buy_name
    FROM {{ ref('stg_snapchat__adgroup_dim') }}
),

stg_snapchat__ad_dim AS (
    SELECT
        media_buy_id,
        creative_id,
        creative_name
    FROM {{ ref('stg_snapchat__ad_dim') }}
),

hierarchy_base AS (
    SELECT

        -- Advertiser
        adv.advertiser_id,
        adv.advertiser_name,

        -- Campaign
        camp.campaign_id,
        camp.campaign_name,

        -- Media Buy
        ag.media_buy_id,
        ag.media_buy_name,

        -- Creative
        ad.creative_id,
        ad.creative_name,

        -- Metadata
        CURRENT_TIMESTAMP() AS insertion_timestamp

    FROM stg_snapchat__ad_dim AS ad
        FULL OUTER JOIN stg_snapchat__adgroup_dim AS ag
            ON ad.media_buy_id = ag.media_buy_id
        FULL OUTER JOIN stg_snapchat__campaign_dim AS camp
            ON ag.campaign_id = camp.campaign_id
        FULL OUTER JOIN stg_snapchat__advertiser_dim AS adv
            ON camp.advertiser_id = adv.advertiser_id
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id, campaign_id, media_buy_id, creative_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM hierarchy_base
    QUALIFY row_num = 1
)

SELECT
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    * EXCEPT (row_num)
FROM dedup
