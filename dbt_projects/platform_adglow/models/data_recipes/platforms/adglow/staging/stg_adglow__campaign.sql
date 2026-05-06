{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "adglow"],
        enabled = var('include_adglow', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_adglow', 'raw_adglow_campaigns_*') }}
    WHERE
        1 = 1
),

transformations AS (
    SELECT

        -- Advertiser
        CAST(account_id AS STRING) AS advertiser_id,
        CAST(account_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(status AS STRING) AS campaign_status,
        SAFE.PARSE_DATE('%Y%m%d', start_date) AS campaign_start_date,
        SAFE.PARSE_DATE('%Y%m%d', end_date) AS campaign_end_date,

        -- Metadata
        table_suffix AS table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'advertiser_id',
        'campaign_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
