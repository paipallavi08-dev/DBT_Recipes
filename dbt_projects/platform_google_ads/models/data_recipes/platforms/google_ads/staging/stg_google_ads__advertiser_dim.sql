{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "google_ads"],
        enabled = var('include_google_ads', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_google_ads', 'raw_google-ads_metadata-account-budget_*') }}
),

transformations AS (
    SELECT

        -- Advertiser
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(customer_name AS STRING) AS advertiser_name,
        CAST(account_budget_id AS STRING) AS advertiser_budget_id,
        CAST(account_budget_name AS STRING) AS advertiser_budget_name,
        CAST(account_budget_proposed_start_date_time AS TIMESTAMP) AS advertiser_budget_proposed_start_date_time,
        CAST(account_budget_proposed_end_date_time AS TIMESTAMP) AS advertiser_budget_proposed_end_date_time,
        CAST(account_budget_proposed_end_time_type AS STRING) AS advertiser_budget_proposed_end_time_type,
        CAST(account_budget_proposed_spending_limit AS NUMERIC) AS advertiser_budget,
        CAST(account_budget_approved_start_date_time AS TIMESTAMP) AS advertiser_budget_approved_start_date_time,
        CAST(account_budget_approved_end_date_time AS TIMESTAMP) AS advertiser_budget_approved_end_date_time,
        CAST(account_budget_approved_end_time_type AS STRING) AS advertiser_budget_approved_end_time_type,
        CAST(account_budget_approved_spending_limit AS NUMERIC) AS advertiser_budget_approved_spending_limit,

        -- Metadata
        table_suffix AS table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'advertiser_id',
        'advertiser_budget_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
