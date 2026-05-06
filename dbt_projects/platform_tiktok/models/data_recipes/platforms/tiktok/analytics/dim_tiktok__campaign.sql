{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "tiktok"],
        schema = 'analytics',
        enabled = var('include_tiktok', false)
    )
}}

WITH stg_tiktok__campaign_dim AS (
    SELECT
        '1_Campaign_Dim' AS granularity,
        campaign_id,
        campaign_name,
        campaign_type,
        campaign_category,
        campaign_objective,
        campaign_budget,
        campaign_budget_mode,
        insertion_timestamp
    FROM {{ ref('stg_tiktok__campaign_dim') }}

),

stg_tiktok__campaign__reach_lifetime AS (
    SELECT
        '2_Campaign_Lifetime' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_type,
        CAST(NULL AS STRING) AS campaign_category,
        CAST(NULL AS STRING) AS campaign_objective,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS STRING) AS campaign_budget_mode,
        insertion_timestamp
    FROM {{ ref('stg_tiktok__campaign__reach_lifetime') }}
),

union_ctes AS (
    SELECT * FROM stg_tiktok__campaign_dim
    UNION ALL
    SELECT * FROM stg_tiktok__campaign__reach_lifetime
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
        base.campaign_type,
        base.campaign_category,
        base.campaign_objective,
        base.campaign_budget,
        base.campaign_budget_mode,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "tiktok"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY granularity ASC, insertion_timestamp DESC -- Prioritise Campaign Dim over Campaign Lifetime.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
