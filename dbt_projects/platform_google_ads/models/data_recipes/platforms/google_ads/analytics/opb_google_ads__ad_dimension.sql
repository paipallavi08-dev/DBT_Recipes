{{ dbt_measure_utils.standardised_materialisation_config(type = 'view') }}

{{
    config(
        schema = 'analytics',
        tags = ['analytics', 'google_ads'],
        enabled = var('include_google_ads', false) and var('include_olive', false)
    )
}}

WITH

transformations AS (
    SELECT
        '{{ var('subunit') }}' AS client,
        add.advertiser_name AS account,
        CAST(add.advertiser_id AS {{ dbt.type_bigint() }}) AS customer_id,
        CAST(mcc.mcc_id AS {{ dbt.type_bigint() }}) AS manager_id,
        CAST(add.media_buy_id AS {{ dbt.type_bigint() }}) AS ad_group_id,
        add.media_buy_name AS ad_group,
        CAST(add.campaign_id AS {{ dbt.type_bigint() }}) AS campaign_id,
        add.campaign_name AS campaign,
        CAST(add.creative_id AS {{ dbt.type_bigint() }}) AS ad_id,
        add.creative_name AS ad,
        SAFE_CAST(
            COALESCE(
                NULLIF(REGEXP_EXTRACT(creative_tracking_url_template, r'http.*/ddm/clk/.*;(\d+);.*'), ''),
                NULLIF(REGEXP_EXTRACT(creative_tracking_url_template, r'http.*/ddm/trackclk/N.*/B.*\.(\d+).*'), '')
            ) AS {{ dbt.type_bigint() }}
        ) AS dcm_placement_id,
        SAFE_CAST(
            COALESCE(
                NULLIF(REGEXP_EXTRACT(creative_name, r'OPID-(\d+)'), ''),
                NULLIF(REGEXP_EXTRACT(media_buy_name, r'OPID-(\d+)'), '')
            ) AS {{ dbt.type_bigint() }}
        ) AS olive_placement_id,
        add.insertion_timestamp AS load_date,
        ROW_NUMBER() OVER (
            PARTITION BY add.advertiser_id, add.campaign_id, add.media_buy_id, add.creative_id
            ORDER BY add.insertion_timestamp DESC
        ) AS row_num
    FROM {{ ref('stg_google_ads__ad_dim') }} AS add
        LEFT JOIN {{ ref('stg_google_ads__mcc_tree') }} AS mcc
            ON add.advertiser_id = mcc.advertiser_id
)

SELECT
    client,
    account,
    customer_id,
    manager_id,
    ad_group_id,
    ad_group,
    campaign_id,
    campaign,
    ad_id,
    ad,
    dcm_placement_id,
    olive_placement_id,
    load_date
FROM transformations
WHERE row_num = 1
