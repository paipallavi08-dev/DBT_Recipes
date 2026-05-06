{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "twitter_ads"],
        schema = 'analytics',
        enabled = var('include_twitter_ads', false)
    )
}}

WITH stg_twitter_ads__ad AS (
    SELECT
        '1_Ad' AS granularity,
        campaign_id,
        campaign_name,
        campaign_category,
        campaign_entity_status,
        campaign_frequency_cap,
        {{ dbt_measure_utils.convert_micros('campaign_budget') }} AS campaign_budget,
        campaign_daily_budget_amount_local_micro,
        campaign_billing_code,
        campaign_billing_description,
        insertion_timestamp
    FROM {{ ref('stg_twitter_ads__ad') }}
),

stg_twitter_ads__ad__age AS (
    SELECT
        '2_Age Demographics' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_category,
        CAST(NULL AS STRING) AS campaign_entity_status,
        CAST(NULL AS STRING) AS campaign_frequency_cap,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS INTEGER) AS campaign_daily_budget_amount_local_micro,
        CAST(NULL AS STRING) AS campaign_billing_code,
        CAST(NULL AS STRING) AS campaign_billing_description,
        insertion_timestamp
    FROM {{ ref('stg_twitter_ads__ad__age') }}
),

stg_twitter_ads__ad__gender AS (
    SELECT
        '3_Gender Demographics' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_category,
        CAST(NULL AS STRING) AS campaign_entity_status,
        CAST(NULL AS STRING) AS campaign_frequency_cap,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS INTEGER) AS campaign_daily_budget_amount_local_micro,
        CAST(NULL AS STRING) AS campaign_billing_code,
        CAST(NULL AS STRING) AS campaign_billing_description,
        insertion_timestamp
    FROM {{ ref('stg_twitter_ads__ad__gender') }}
),

union_ctes AS (

    SELECT * FROM stg_twitter_ads__ad
    UNION ALL
    SELECT * FROM stg_twitter_ads__ad__age
    UNION ALL
    SELECT * FROM stg_twitter_ads__ad__gender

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
        base.campaign_category,
        base.campaign_entity_status,
        base.campaign_frequency_cap,
        base.campaign_budget,
        base.campaign_daily_budget_amount_local_micro,
        base.campaign_billing_code,
        base.campaign_billing_description,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "twitter_ads"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
