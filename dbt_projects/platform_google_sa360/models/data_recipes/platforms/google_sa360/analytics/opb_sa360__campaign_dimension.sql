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
        CAST(campaign_id AS {{ dbt.type_bigint() }}) AS campaign_id,
        campaign_name,
        CAST(insertion_timestamp AS date) AS load_datetime,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id, campaign_id
            ORDER BY event_date DESC
        ) AS row_num
    FROM {{ ref('stg_google_sa360__campaign') }}
)

SELECT
    client,
    customer_descriptive_name,
    customer_id,
    customer_account_type,
    campaign_id,
    campaign_name,
    load_datetime
FROM source
WHERE row_num = 1
