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
    FROM {{ source('raw_linkedin', 'raw_linkedin-ads_metadata-creative_*') }}
    WHERE 1 = 1
),

transformations AS (

    SELECT

        -- Advertiser
        CAST(REGEXP_EXTRACT(account, r'(\d+)$') AS STRING) AS advertiser_id,

        -- Campaign
        CAST(REGEXP_EXTRACT(campaign, r'(\d+)$') AS STRING) AS media_buy_id,

        -- Creative      
        CAST(REGEXP_EXTRACT(id, r'(\d+)$') AS STRING) AS creative_id,

        SAFE_CAST(createdat_date AS DATE) AS created_date,
        SAFE_CAST(createdat AS TIMESTAMP) AS created_time,
        table_suffix AS table_suffix

    FROM source

)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
            'advertiser_id',
            'media_buy_id',
            'creative_id',
            'table_suffix'
        ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
