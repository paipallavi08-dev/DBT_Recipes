{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH stg_google_ads__ad_dim AS (
    SELECT
        'Creative' AS granularity,
        campaign_id,
        campaign_name,
        campaign_status,
        campaign_start_date,
        campaign_end_date,
        campaign_type,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        campaign_goal_type,
        CAST(NULL AS STRING) AS campaign_bid_strategy_type,
        insertion_timestamp
    FROM {{ ref('stg_google_ads__ad_dim') }}
),

stg_google_ads__campaign_dim AS (
    SELECT
        'Campaign' AS granularity,
        campaign_id,
        campaign_name,
        campaign_status,
        campaign_start_date,
        campaign_end_date,
        campaign_type,
        campaign_budget,
        campaign_goal_type,
        campaign_bid_strategy_type,
        insertion_timestamp
    FROM {{ ref('stg_google_ads__campaign_dim') }}
),

union_ctes AS (

    SELECT * FROM stg_google_ads__ad_dim
    UNION ALL
    SELECT * FROM stg_google_ads__campaign_dim

),

transformations AS (
    SELECT
        base.granularity,
        base.campaign_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "campaign_name",
            lookup_source_column = "campaign_name",
            table_alias = "friendly_names_lookup",
            target_column = "campaign_name"
        ) }}
        base.campaign_status,
        base.campaign_start_date,
        base.campaign_end_date,
        base.campaign_type,
        base.campaign_budget,
        base.campaign_goal_type,
        {{ platform_data_mapping.apply_data_hygiene_fields(
            lookup_dimension = "campaign_bid_strategy_type",
            lookup_source_column = "campaign_bid_strategy_type",
            table_alias = "hygiene_lookup",
            target_column = "campaign_bid_strategy_type"
        ) }}
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "google_ads"
    ) }}
    {{ platform_data_mapping.apply_data_hygiene_join(
        lookup_dimension = "campaign_bid_strategy_type",
        lookup_source_column = "campaign_bid_strategy_type",
        table_alias = "hygiene_lookup"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY granularity ASC, insertion_timestamp DESC  -- Prioritise campaign (incl. Budget) over creative.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
