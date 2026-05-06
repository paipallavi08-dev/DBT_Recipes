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
    FROM {{ source('raw_google_ads', 'raw_google-ads_mcc-tree_*') }}
),

transformations AS (
    SELECT
        CAST(customer_id AS STRING) AS advertiser_id,
        CAST(customer_name AS STRING) AS advertiser_name,
        CAST(mcc_id AS STRING) AS mcc_id,
        CAST(time_zone AS STRING) AS time_zone,
        {{ cast_char_as_bool("can_manage_clients") }} AS can_manage_clients,
        table_suffix
    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'advertiser_id'
    ]) }} AS unique_identifier_key,
    *,
    {{ dbt.current_timestamp() }} AS insertion_timestamp
FROM transformations
