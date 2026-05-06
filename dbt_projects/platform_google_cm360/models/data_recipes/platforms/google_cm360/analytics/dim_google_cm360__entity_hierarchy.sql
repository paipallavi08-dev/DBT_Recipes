{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH

stg_google_cm360__ad AS (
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

    FROM {{ ref('stg_google_cm360__ad') }}
),

stg_google_cm360__ad_conversion AS (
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

    FROM {{ ref('stg_google_cm360__ad_conversion') }}
),

union_ctes AS (

    SELECT * FROM stg_google_cm360__ad
    UNION ALL
    SELECT * FROM stg_google_cm360__ad_conversion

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
