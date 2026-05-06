{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "adform"],
        enabled = var('include_adform', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_adform', 'raw_adform_client-and-campaign-dimensions_*') }}
),

transformations AS (
    SELECT

        -- Advertiser
        CAST(clientid AS STRING) AS advertiser_id,
        CAST(client AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaignid AS STRING) AS campaign_id,
        CAST(campaign AS STRING) AS campaign_name,
        CAST(campaigntype AS STRING) AS campaign_type,
        CAST(TIMESTAMP(campaignstartdate) AS DATE) AS campaign_start_date,
        CAST(TIMESTAMP(campaignenddate) AS DATE) AS campaign_end_date,
        CAST(campaigncurrency AS STRING) AS campaign_currency,
        CAST(campaignbudget AS NUMERIC) AS campaign_budget,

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
