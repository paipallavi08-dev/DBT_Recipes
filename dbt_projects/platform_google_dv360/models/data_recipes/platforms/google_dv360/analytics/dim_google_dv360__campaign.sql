{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_dv360"],
        enabled = var('include_google_dv360', false)
    )
}}

WITH stg_google_dv360__ad_conversion AS (
    SELECT
        '1_Ad_Conversion' AS granularity,
        campaign_id,
        campaign_name,
        campaign_status,
        campaign_partner_id,
        campaign_partner_name,
        campaign_budget_segment_name,
        campaign_budget_segment_start_date,
        campaign_budget_segment_end_date,
        campaign_objective,
        current_campaign_goal_type,
        campaign_goal_type,
        campaign_start_date,
        campaign_end_date,
        campaign_budget,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360__ad_conversion') }}
),

stg_google_dv360__campaign__reach_lifetime AS (
    SELECT
        '2_Campaign_Lifetime' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_status,
        CAST(partner_id AS STRING) AS campaign_partner_id,
        CAST(NULL AS STRING) AS campaign_partner_name,
        CAST(NULL AS STRING) AS campaign_budget_segment_name,
        CAST(NULL AS DATE) AS campaign_budget_segment_start_date,
        CAST(NULL AS DATE) AS campaign_budget_segment_end_date,
        CAST(NULL AS STRING) AS campaign_objective,
        CAST(NULL AS STRING) AS current_campaign_goal_type,
        CAST(NULL AS STRING) AS campaign_goal_type,
        campaign_start_date,
        campaign_end_date,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360__campaign__reach_lifetime') }}
),

stg_google_dv360__adgroup__audience AS (
    SELECT
        '3_Adgroup_Audience' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_status,
        campaign_partner_id,
        campaign_partner_name,
        CAST(NULL AS STRING) AS campaign_budget_segment_name,
        CAST(NULL AS DATE) AS campaign_budget_segment_start_date,
        CAST(NULL AS DATE) AS campaign_budget_segment_end_date,
        CAST(NULL AS STRING) AS campaign_objective,
        CAST(NULL AS STRING) AS current_campaign_goal_type,
        CAST(NULL AS STRING) AS campaign_goal_type,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360__adgroup__audience') }}
),

union_ctes AS (
    SELECT * FROM stg_google_dv360__ad_conversion
    UNION ALL
    SELECT * FROM stg_google_dv360__campaign__reach_lifetime
    UNION ALL
    SELECT * FROM stg_google_dv360__adgroup__audience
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
        base.campaign_partner_id,
        base.campaign_partner_name,
        base.campaign_budget_segment_name,
        base.campaign_objective,
        base.campaign_goal_type,
        base.campaign_start_date,
        base.campaign_end_date,
        base.campaign_budget,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "google_dv360"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY granularity ASC, insertion_timestamp DESC -- Prioritise Ad Conversion over Campaign Lifetime and Adgroup Audience.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
