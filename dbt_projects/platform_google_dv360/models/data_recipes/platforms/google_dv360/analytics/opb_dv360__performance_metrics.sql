{{ dbt_measure_utils.standardised_materialisation_config(type = 'view') }}

{{
    config(
        schema = 'analytics',
        tags = ['analytics', 'google_dv360'],
        enabled = var('include_google_dv360', false) and var('include_olive', false)
    )
}}

SELECT
    '{{ var('subunit') }}' AS client,
    fad.event_date AS activity_date,
    dcr.creative_name AS creative,
    SAFE_CAST(fad.creative_id AS {{ dbt.type_bigint() }}) AS creative_id,
    SAFE_CAST(fad.advertiser_id AS {{ dbt.type_bigint() }}) AS advertiser_id,
    dav.advertiser_name AS advertiser,
    SAFE_CAST(fad.cm360_placement_id AS {{ dbt.type_bigint() }}) AS dcm_placement_id,
    SAFE_CAST(fad.campaign_id AS {{ dbt.type_bigint() }}) AS insertion_order_id,
    dcp.campaign_name AS insertion_order,
    dmb.media_buy_name AS line_item,
    SAFE_CAST(fad.media_buy_id AS {{ dbt.type_bigint() }}) AS line_item_id,
    fad.total_media_cost_usd,
    fad.costs AS total_media_cost_advertiser_currency,
    fad.insertion_timestamp AS load_date
FROM {{ ref('fct_google_dv360__ad') }} AS fad
    LEFT JOIN {{ ref('dim_google_dv360__advertiser') }} AS dav
        ON
            fad.advertiser_id = dav.advertiser_id
    LEFT JOIN {{ ref('dim_google_dv360__campaign') }} AS dcp
        ON
            fad.campaign_id = dcp.campaign_id
    LEFT JOIN {{ ref('dim_google_dv360__media_buy') }} AS dmb
        ON
            fad.media_buy_id = dmb.media_buy_id
    LEFT JOIN {{ ref('dim_google_dv360__creative') }} AS dcr
        ON
            fad.creative_id = dcr.creative_id
