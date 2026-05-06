{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "snapchat"],
        enabled = var('include_snapchat', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_snapchat', 'raw_snapchat_metadata-account_*') }}
    WHERE 1 = 1
),

transformations AS (

    SELECT

        -- Advertiser
        CAST(id AS STRING) AS advertiser_id,
        CAST(name AS STRING) AS advertiser_name,
        CAST(type AS STRING) AS advertiser_type,
        CAST(status AS STRING) AS advertiser_status,
        CAST(advertiser_organization_id AS STRING) AS advertiser_organization_id,
        CAST(lifetime_spend_cap_micro AS NUMERIC) AS advertiser_budget,

        CAST(organization_id AS STRING) AS organization_id,
        CAST(funding_source_ids AS STRING) AS funding_source_ids,
        CAST(currency AS STRING) AS currency,
        CAST(timezone AS STRING) AS timezone,
        CAST(billing_center_id AS STRING) AS billing_center_id,
        CAST(billing_type AS STRING) AS billing_type,
        CAST(agency_representing_client AS STRING) AS agency_representing_client,
        CAST(client_paying_invoices AS STRING) AS client_paying_invoices,
        CAST(agency_client_metadata AS STRING) AS agency_client_metadata,
        CAST(regulations AS STRING) AS regulations,
        CAST(po_number AS STRING) AS po_number,

        SAFE_CAST(updated_at AS TIMESTAMP) AS updated_at,
        SAFE_CAST(created_at AS TIMESTAMP) AS created_at,

        table_suffix AS table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'advertiser_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
