{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "microsoft_ads"],
        enabled = var('include_microsoft_ads', false)
    )
}}

WITH stg_microsoft_ads__ad_conversion AS (
    SELECT
        '1_Creative' AS granularity,
        campaign_id,
        campaign_name,
        campaign_type,
        campaign_category,
        campaign_goal_type,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__ad_conversion') }}
),

stg_microsoft_ads__campaign_conversion AS (
    SELECT
        '2_Campaign' AS granularity,
        campaign_id,
        campaign_name,
        campaign_type,
        campaign_category,
        campaign_goal_type,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__campaign_conversion') }}
),

stg_microsoft_ads__keyword_conversion AS (
    SELECT
        '3_Keyword' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_type,
        campaign_category,
        campaign_goal_type,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__keyword_conversion') }}
),

stg_microsoft_ads__adgroup__age_gender AS (
    SELECT
        '4_Age Gender' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_type,
        CAST(NULL AS STRING) AS campaign_category,
        CAST(NULL AS STRING) AS campaign_goal_type,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__adgroup__age_gender') }}
),

union_ctes AS (

    SELECT * FROM stg_microsoft_ads__ad_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__campaign_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__keyword_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__adgroup__age_gender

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
        base.campaign_goal_type,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "microsoft_ads"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY insertion_timestamp DESC, granularity ASC  -- Prioritise campaign and then creative over keyword.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
