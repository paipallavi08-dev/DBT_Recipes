{{ dbt_measure_utils.standardised_materialisation_config(type = 'view') }}

{{
    config(
        schema = 'analytics',
        tags = ['analytics', 'facebook_ads'],
        enabled = var('include_facebook_ads', false) and var('include_olive', false)
    )
}}

WITH

transformations AS (
    SELECT DISTINCT
        '{{ var('subunit') }}' AS client,
        creative_id AS id,
        creative_name AS name,
        CAST(advertiser_id AS {{ dbt.type_bigint() }}) AS account_id,
        media_buy_id AS adset_id,
        media_buy_name AS adset,
        CAST(campaign_id AS {{ dbt.type_bigint() }}) AS campaign_id,
        campaign_name AS campaign,
        creative_asset_id AS creative_id,
        insertion_timestamp AS load_date
    FROM {{ ref('stg_facebook_ads__ad_dim') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY id
            ORDER BY load_date DESC
        ) AS row_num
    FROM transformations
)

SELECT
    client,
    id,
    name,
    account_id,
    adset_id,
    adset,
    campaign_id,
    campaign,
    creative_id,
    load_date
FROM dedup
WHERE row_num = 1
