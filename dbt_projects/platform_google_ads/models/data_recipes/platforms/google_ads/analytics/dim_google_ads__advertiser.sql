{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH

stg_google_ads__ad_dim AS (
    SELECT
        'Creative' AS granularity,
        advertiser_id,
        advertiser_name,
        CAST(NULL AS STRING) AS advertiser_budget_id,
        CAST(NULL AS STRING) AS advertiser_budget_name,
        CAST(NULL AS TIMESTAMP) AS advertiser_budget_proposed_start_date_time,
        CAST(NULL AS TIMESTAMP) AS advertiser_budget_proposed_end_date_time,
        CAST(NULL AS NUMERIC) AS advertiser_budget,
        insertion_timestamp
    FROM {{ ref('stg_google_ads__ad_dim') }}
),

stg_google_ads__campaign_dim AS (
    SELECT
        'Campaign' AS granularity,
        advertiser_id,
        advertiser_name,
        CAST(NULL AS STRING) AS advertiser_budget_id,
        CAST(NULL AS STRING) AS advertiser_budget_name,
        CAST(NULL AS TIMESTAMP) AS advertiser_budget_proposed_start_date_time,
        CAST(NULL AS TIMESTAMP) AS advertiser_budget_proposed_end_date_time,
        CAST(NULL AS NUMERIC) AS advertiser_budget,
        insertion_timestamp
    FROM {{ ref('stg_google_ads__campaign_dim') }}
),

stg_google_ads__advertiser_dim AS (
    SELECT
        'Advertiser' AS granularity,
        advertiser_id,
        advertiser_name,
        advertiser_budget_id,
        advertiser_budget_name,
        advertiser_budget_proposed_start_date_time,
        advertiser_budget_proposed_end_date_time,
        advertiser_budget,
        insertion_timestamp
    FROM {{ ref('stg_google_ads__advertiser_dim') }}
),

union_ctes AS (

    SELECT * FROM stg_google_ads__ad_dim
    UNION ALL
    SELECT * FROM stg_google_ads__campaign_dim
    UNION ALL
    SELECT * FROM stg_google_ads__advertiser_dim

),

transformations AS (
    SELECT
        base.granularity,
        base.advertiser_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "advertiser_name",
            lookup_source_column = "advertiser_name",
            table_alias = "friendly_names_lookup",
            target_column = "advertiser_name"
        ) }}
        base.advertiser_budget_id,
        base.advertiser_budget_name,
        base.advertiser_budget_proposed_start_date_time,
        base.advertiser_budget_proposed_end_date_time,
        base.advertiser_budget,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "advertiser_name",
        lookup_source_column = "advertiser_name",
        table_alias = "friendly_names_lookup",
        platform = "google_ads"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id
            ORDER BY insertion_timestamp DESC, granularity ASC  -- Prioritise advertiser (incl. additional columns) over creative and campaign.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
