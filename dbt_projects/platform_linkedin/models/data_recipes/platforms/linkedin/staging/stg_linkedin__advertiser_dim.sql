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
    FROM {{ source('raw_linkedin', 'raw_linkedin-ads_metadata-account_*') }}
    WHERE 1 = 1
),

transformations AS (

    SELECT

        -- Advertiser
        CAST(id AS STRING) AS advertiser_id,
        CAST(name AS STRING) AS advertiser_name,
        CAST(status AS STRING) AS advertiser_status,
        CAST(currency AS STRING) AS advertiser_currency,
        SAFE_CAST(changeauditstamps_created_time_date AS DATE) AS change_audit_stamps_created_date,
        SAFE_CAST(changeauditstamps_created_time AS TIMESTAMP) AS change_audit_stamps_created_time,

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
