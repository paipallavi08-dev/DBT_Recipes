{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "pinterest"],
        enabled = var('include_pinterest', false)
    )
}}

WITH
source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_pinterest', 'raw_pinterest_campaign-reach-and-frequency_*') }}
),

transformations AS (
    SELECT

        -- Advertiser
        CAST(ad_account_id AS STRING) AS advertiser_id,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(DATETIME(campaign_start_time) AS DATE) AS campaign_start_date,
        CAST(DATETIME(campaign_end_time) AS DATE) AS campaign_end_date,

        -- Measures
        COALESCE(CAST(total_impression_user AS INTEGER), 0) AS reach,
        COALESCE(CAST(total_impression_frequency AS NUMERIC), 0) AS frequency,
        COALESCE(CAST(paid_impressions AS INTEGER), 0) AS paid_impressions,
        COALESCE(CAST(paid_impression AS INTEGER), 0) AS paid_impression,
        COALESCE(CAST(earned_impressions AS INTEGER), 0) AS earned_impressions,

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
