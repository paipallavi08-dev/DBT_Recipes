{{ dbt_measure_utils.standardised_materialisation_config(type = 'view') }}

{{
    config(
        schema = 'analytics',
        tags = ['analytics', 'google_sa360'],
        enabled = var('include_google_sa360', false) and var('include_olive', false)
    )
}}

WITH

source AS (
    SELECT
        '{{ var('subunit') }}' AS client,
        advertiser_name AS customer_descriptive_name,
        CAST(advertiser_id AS {{ dbt.type_bigint() }}) AS customer_id,
        site_name AS customer_account_type,
        campaign_name,
        CAST(campaign_id AS {{ dbt.type_bigint() }}) AS campaign_id,
        media_buy_name AS ad_group_name,
        CAST(media_buy_id AS {{ dbt.type_bigint() }}) AS ad_group_id,
        CAST(insertion_timestamp AS DATE) AS load_datetime,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id, campaign_id, media_buy_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM {{ ref('stg_google_sa360__adgroup') }}
)

SELECT
    client,
    customer_descriptive_name,
    customer_id,
    customer_account_type,
    campaign_name,
    campaign_id,
    ad_group_name,
    ad_group_id,
    load_datetime
FROM source
WHERE row_num = 1
