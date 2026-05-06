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
    FROM {{ source('raw_google_ads', 'raw_google-ads_campaign-criterion-report_*') }}
),

transformations AS (
    SELECT
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_criterion_id AS STRING) AS campaign_criterion_id,
        CAST(campaign_criterion_type AS STRING) AS campaign_criterion_type,
        {{ cast_char_as_bool("campaign_criterion_is_negative") }} AS campaign_criterion_is_negative,
        CAST(campaign_criterion_country_code AS STRING) AS campaign_criterion_country_code,
        table_suffix
    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'campaign_id',
        'campaign_criterion_id'
    ]) }} AS unique_identifier_key,
    *,
    {{ dbt.current_timestamp() }} AS insertion_timestamp
FROM transformations
