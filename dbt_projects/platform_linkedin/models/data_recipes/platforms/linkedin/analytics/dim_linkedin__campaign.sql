{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "linkedin"],
        enabled = var('include_linkedin', false)
    )
}}

WITH stg_linkedin__ad AS (
    SELECT
        '1_Ad' AS granularity,
        campaign_id,
        campaign_name,
        campaign_budget,
        campaign_category,
        campaign_status,
        campaign_cost_type,
        campaign_targeting_criteria_excluded,
        campaign_targeting_criteria_included,
        campaign_type,
        campaign_start_date,
        campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_linkedin__ad') }}
),

stg_linkedin__ad_conversion AS (
    SELECT
        '2_Ad_Conversion' AS granularity,
        campaign_id,
        campaign_name,
        campaign_budget,
        campaign_category,
        campaign_status,
        campaign_cost_type,
        campaign_targeting_criteria_excluded,
        campaign_targeting_criteria_included,
        campaign_type,
        campaign_start_date,
        campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_linkedin__ad_conversion') }}
),

stg_linkedin__campaign__reach_lifetime AS (
    SELECT
        '3_Campaign_Lifetime' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS STRING) AS campaign_category,
        CAST(NULL AS STRING) AS campaign_status,
        CAST(NULL AS STRING) AS campaign_cost_type,
        CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
        CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
        CAST(NULL AS STRING) AS campaign_type,
        campaign_start_date,
        campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_linkedin__campaign__reach_lifetime') }}
),

union_ctes AS (
    SELECT * FROM stg_linkedin__ad
    UNION ALL
    SELECT * FROM stg_linkedin__ad_conversion
    UNION ALL
    SELECT * FROM stg_linkedin__campaign__reach_lifetime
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
        base.campaign_budget,
        base.campaign_category,
        base.campaign_status,
        base.campaign_cost_type,
        base.campaign_targeting_criteria_excluded,
        base.campaign_targeting_criteria_included,
        base.campaign_type,
        base.campaign_start_date,
        base.campaign_end_date,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "linkedin"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY granularity ASC, insertion_timestamp DESC -- Prioritise Ad and Ad Conversion over Campaign Lifetime.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
