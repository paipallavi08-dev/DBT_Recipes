{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "double_verify"],
        enabled = var('include_double_verify', false)
    )
}}

WITH

stg_double_verify__ads AS (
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
        CAST(NULL AS STRING) AS creative_name,

        -- Metadata
        CURRENT_TIMESTAMP() AS insertion_timestamp

    FROM {{ ref('stg_double_verify__ad') }}
),

stg_double_verify__youtube AS (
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
        CAST(NULL AS STRING) AS creative_id,
        CAST(NULL AS STRING) AS creative_name,

        -- Metadata
        CURRENT_TIMESTAMP() AS insertion_timestamp

    FROM {{ ref('stg_double_verify__adgroup__youtube') }}
),

union_ctes AS (
    SELECT * FROM stg_double_verify__ads
    UNION ALL
    SELECT * FROM stg_double_verify__youtube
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
