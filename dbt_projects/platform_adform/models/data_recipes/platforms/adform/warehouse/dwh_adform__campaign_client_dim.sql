{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "warehouse",
        tags = ["warehouse", "adform"],
        enabled = var('include_adform', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH

stg_adform__campaign_client_dim AS (
    SELECT * FROM {{ ref('stg_adform__campaign_client_dim') }}
),

dedup_stg_adform__campaign_client_dim AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                advertiser_id,
                campaign_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM stg_adform__campaign_client_dim
    QUALIFY row_num = 1
),

transformations AS (
    SELECT

        -- Advertiser
        advertiser_id,
        advertiser_name,

        -- Campaign
        campaign_id,
        campaign_name,
        campaign_type,
        campaign_start_date,
        campaign_end_date,
        campaign_currency,
        campaign_budget,

        -- Metadata
        insertion_timestamp

    FROM dedup_stg_adform__campaign_client_dim

)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'advertiser_id',
        'campaign_id'
    ]) }} AS unique_identifier_key,
    *

FROM transformations
