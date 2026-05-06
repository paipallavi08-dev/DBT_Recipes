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
        CAST(advertiser_id AS {{ dbt.type_bigint() }}) AS account_id,
        advertiser_name AS name,
        currency,
        insertion_timestamp AS load_date
    FROM {{ ref('stg_facebook_ads__ad_dim') }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY account_id
            ORDER BY load_date DESC
        ) AS row_num
    FROM transformations
)

SELECT
    client,
    account_id,
    name,
    currency,
    load_date
FROM dedup
WHERE row_num = 1
