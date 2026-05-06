{{ dbt_measure_utils.standardised_materialisation_config(type = 'view') }}

{{
    config(
        schema = 'analytics',
        tags = ['analytics', 'google_ads'],
        enabled = var('include_google_ads', false) and var('include_olive', false)
    )
}}

WITH

all_accounts AS (
    SELECT
        CAST(advertiser_id AS {{ dbt.type_bigint() }}) AS account_id,
        advertiser_name AS account_name,
        CAST(mcc_id AS {{ dbt.type_bigint() }}) AS manager_id
    FROM {{ ref('stg_google_ads__mcc_tree') }}
    UNION ALL
    SELECT * FROM (
        SELECT DISTINCT
            customer_id AS account_id,
            account AS account_name,
            manager_id AS manager_id
        FROM {{ ref('opb_google_ads__ad_dimension') }}
    )
    WHERE account_id NOT IN (
        SELECT CAST(mcc.advertiser_id AS {{ dbt.type_bigint() }})
        FROM {{ ref('stg_google_ads__mcc_tree') }} AS mcc
    )
),

transformations AS (
    SELECT
        acc.account_id AS account_id,
        acc.account_name AS account_name,
        acc.manager_id AS manager_id,
        SAFE_CAST(cam.campaign_id AS {{ dbt.type_bigint() }}) AS campaign_id,
        cam.campaign_name AS campaign_name,
        cam.campaign_status AS campaign_status,
        cam.campaign_start_date AS campaign_start_date,
        cam.campaign_end_date AS campaign_end_date,
        ads.ad AS ad_headline,
        ads.ad_id AS ad_id,
        ads.ad_group_id AS adgroup_id,
        ads.ad_group AS adgroup_name
    FROM all_accounts AS acc
        LEFT JOIN {{ ref('stg_google_ads__campaign_dim') }} AS cam
            ON acc.account_id = CAST(cam.advertiser_id AS {{ dbt.type_bigint() }})
        LEFT JOIN {{ ref('opb_google_ads__ad_dimension') }} AS ads
            ON CAST(cam.campaign_id AS {{ dbt.type_bigint() }}) = ads.campaign_id
)

SELECT *
FROM transformations
