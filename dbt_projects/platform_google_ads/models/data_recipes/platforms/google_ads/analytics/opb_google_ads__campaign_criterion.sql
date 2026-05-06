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
        CAST(campaign_id AS {{ dbt.type_bigint() }}) AS campaign_id,
        campaign_criterion_type,
        CAST(advertiser_id AS {{ dbt.type_bigint() }}) AS customer_id,
        CAST(campaign_criterion_id AS {{ dbt.type_bigint() }}) AS campaign_criterion_criterion_id,
        campaign_criterion_is_negative AS campaign_criterion_negative
    FROM {{ ref('stg_google_ads__campaign_criterion') }}
)

SELECT *
FROM transformations
