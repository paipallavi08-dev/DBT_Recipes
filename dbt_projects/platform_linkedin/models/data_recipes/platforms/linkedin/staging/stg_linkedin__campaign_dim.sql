{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = 'staging',
        tags = ["staging", "linkedin"],
        enabled = var('include_linkedin', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_linkedin', 'raw_linkedin-ads_metadata-campaign_*') }}
    WHERE 1 = 1
),

transformations AS (

    SELECT

        -- Advertiser
        CAST(REGEXP_EXTRACT(account, r'(\d+)$') AS STRING) AS advertiser_id,

        -- Media Buy
        CAST(id AS STRING) AS media_buy_id,
        CAST(name AS STRING) AS media_buy_name,

        -- Campaign
        CAST(campaigngroup AS STRING) AS campaign_name,
        CAST(objectivetype AS STRING) AS campaign_category,
        CAST(status AS STRING) AS campaign_status,
        CAST(type AS STRING) AS campaign_type,
        CAST(dailybudget_amount AS NUMERIC) AS campaign_budget,
        CAST(dailybudget_currencycode AS STRING) AS campaign_daily_budget_currency,
        SAFE_CAST(runschedule_start_date AS DATE) AS campaign_start_date,
        SAFE_CAST(runschedule_end_date AS DATE) AS campaign_end_date,
        SAFE_CAST(runschedule_start AS TIMESTAMP) AS campaign_start_time,
        SAFE_CAST(runschedule_end AS TIMESTAMP) AS campaign_end_time,
        CAST(servingstatuses AS STRING) AS campaign_serving_statuses,
        CAST(locale_country AS STRING) AS campaign_locale_country,
        CAST(locale_language AS STRING) AS campaign_locale_language,
        CAST(costtype AS STRING) AS campaign_cost_type,
        CAST(unitcost_amount AS NUMERIC) AS campaign_unit_cost,
        CAST(unitcost_currencycode AS STRING) AS campaign_unit_cost_currency,

        SAFE_CAST(changeauditstamps_created_time_date AS TIMESTAMP) AS change_audit_stamps_created_date,
        SAFE_CAST(changeauditstamps_created_time AS TIMESTAMP) AS change_audit_stamps_created_time,

        table_suffix AS table_suffix

    FROM source
)


SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'advertiser_id',
            'media_buy_id',
            'campaign_name',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
