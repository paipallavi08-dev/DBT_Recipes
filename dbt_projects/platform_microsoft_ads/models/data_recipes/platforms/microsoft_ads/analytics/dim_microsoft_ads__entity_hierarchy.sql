{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "microsoft_ads"],
        enabled = var('include_microsoft_ads', false)
    )
}}

WITH dwh_microsoft_ads__ad_dim AS (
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

    FROM {{ ref('stg_microsoft_ads__ad_conversion') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id, campaign_id, media_buy_id, creative_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM dwh_microsoft_ads__ad_dim
    QUALIFY row_num = 1
)

SELECT
    {{ dbt_measure_utils.generate_entity_hierarchy_id() }} AS entity_hierarchy_id,
    * EXCEPT (row_num)
FROM dedup
