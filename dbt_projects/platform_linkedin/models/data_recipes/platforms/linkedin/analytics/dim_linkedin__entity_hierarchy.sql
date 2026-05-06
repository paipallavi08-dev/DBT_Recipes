{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "linkedin"],
        enabled = var('include_linkedin', false)
    )
}}

WITH

stg_linkedin__advertiser_dim AS (
    SELECT
        advertiser_id,
        advertiser_name
    FROM {{ ref('stg_linkedin__advertiser_dim') }}
),

stg_linkedin__campaign_dim AS (
    SELECT
        media_buy_id,
        media_buy_name
    FROM {{ ref('stg_linkedin__campaign_dim') }}
),

stg_linkedin__ad AS (
    SELECT

        -- Advertiser
        advertiser_id,

        -- Campaign
        campaign_id,
        campaign_name,

        -- Media Buy
        media_buy_id,

        -- Creative
        creative_id,
        creative_name

    FROM {{ ref('stg_linkedin__ad') }}
),

hierarchy_base AS (
    SELECT

        -- Advertiser
        COALESCE(ad.advertiser_id, adv.advertiser_id) AS advertiser_id,
        adv.advertiser_name,

        -- Campaign
        ad.campaign_id,
        ad.campaign_name,

        -- Media Buy
        COALESCE(ad.media_buy_id, camp.media_buy_id) AS media_buy_id,
        camp.media_buy_name AS media_buy_name,

        -- Creative
        ad.creative_id,
        ad.creative_name

    FROM stg_linkedin__ad AS ad
        FULL OUTER JOIN stg_linkedin__campaign_dim AS camp
            ON ad.media_buy_id = camp.media_buy_id
        FULL OUTER JOIN stg_linkedin__advertiser_dim AS adv
            ON ad.advertiser_id = adv.advertiser_id

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id, campaign_id, media_buy_id, creative_id
            ORDER BY CURRENT_TIMESTAMP() DESC
        ) AS row_num
    FROM hierarchy_base
    QUALIFY row_num = 1
)

SELECT
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    * EXCEPT (row_num),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
