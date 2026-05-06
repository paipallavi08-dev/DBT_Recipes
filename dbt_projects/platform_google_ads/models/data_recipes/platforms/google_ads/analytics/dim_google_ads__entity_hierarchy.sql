{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH stg_google_ads__ad_dim AS (
    SELECT

        -- Advertiser
        advertiser_id,
        advertiser_name,

        -- Campaign
        campaign_id,
        campaign_name,

        -- Media Buy
        media_buy_id,
        media_buy_name,

        -- Creative
        creative_id,
        creative_name,

        -- Metadata
        insertion_timestamp

    FROM {{ ref('stg_google_ads__ad_dim') }}
),

stg_google_ads__campaign_dim AS (
    SELECT

        -- Advertiser
        advertiser_id,
        advertiser_name,

        -- Campaign
        campaign_id,
        campaign_name,

        -- Default media buy dimensions for PMax campaigns
        'PMAX Campaign-Google Cross-network-Default Media Buy' AS media_buy_id,
        'Default Media Buy' AS media_buy_name,

        --- Default ad dimensions for PMax campaigns
        'PMAX Campaign-Google Cross-network-Default Ad' AS creative_id,
        'Default Ad' AS creative_name,

        -- Metadata
        insertion_timestamp

    FROM {{ ref('stg_google_ads__campaign_dim') }}
),

union_ctes AS (

    SELECT * FROM stg_google_ads__ad_dim
    UNION ALL
    SELECT * FROM stg_google_ads__campaign_dim

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id, campaign_id, media_buy_id, creative_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM union_ctes
    QUALIFY row_num = 1
)

SELECT
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    * EXCEPT (row_num)
FROM dedup
