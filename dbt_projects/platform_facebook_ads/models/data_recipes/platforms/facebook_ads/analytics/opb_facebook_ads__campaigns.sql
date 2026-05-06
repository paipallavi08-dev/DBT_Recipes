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
        CAST(campaign_id AS {{ dbt.type_bigint() }}) AS id,
        campaign_name AS name,
        CAST(advertiser_id AS {{ dbt.type_bigint() }}) AS account_id,
        campaign_start_date AS start_time,
        campaign_end_date AS stop_time,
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
    start_time,
    stop_time,
    load_date
FROM dedup
WHERE row_num = 1
