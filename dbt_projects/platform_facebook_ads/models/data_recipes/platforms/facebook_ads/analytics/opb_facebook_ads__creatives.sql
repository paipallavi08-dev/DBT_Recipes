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
        creative_asset_id AS id,
        creative_library_name AS name,
        CAST(advertiser_id AS {{ dbt.type_bigint() }}) AS account_id,
        creative_url_tags AS url_tags,
        SAFE_CAST(
            COALESCE(
                NULLIF(REGEXP_EXTRACT(creative_url_tags, r'http.*/ddm/clk/.*;(\d+);.*'), ''),
                NULLIF(REGEXP_EXTRACT(creative_url_tags, r'http.*/ddm/trackclk/N.*/B.*\.(\d+).*'), '')
            ) AS {{ dbt.type_bigint() }}
        ) AS dcm_placement_id,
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
    url_tags,
    dcm_placement_id,
    load_date
FROM dedup
WHERE row_num = 1
