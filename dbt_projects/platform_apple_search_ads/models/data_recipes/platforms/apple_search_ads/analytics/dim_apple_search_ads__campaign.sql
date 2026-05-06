{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "apple_search_ads"],
        enabled = var('include_apple_search_ads', false)
    )
}}

WITH

stg_apple_search_ads__adgroup__device AS (
    SELECT
        campaign_id,
        campaign_name,
        campaign_type,
        campaign_status,
        campaign_start_date,
        campaign_end_date,
        campaign_budget,
        insertion_timestamp
    FROM {{ ref('stg_apple_search_ads__adgroup__device') }}
),

stg_apple_search_ads__keyword AS (
    SELECT
        campaign_id,
        campaign_name,
        campaign_type,
        campaign_status,
        campaign_start_date,
        campaign_end_date,
        campaign_budget,
        insertion_timestamp
    FROM {{ ref('stg_apple_search_ads__keyword') }}
),

union_ctes AS (

    SELECT * FROM stg_apple_search_ads__adgroup__device
    UNION ALL
    SELECT * FROM stg_apple_search_ads__keyword

),

transformations AS (
    SELECT
        base.campaign_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "campaign_name",
            lookup_source_column = "campaign_name",
            table_alias = "friendly_names_lookup",
            target_column = "campaign_name"
        ) }}
        base.campaign_type,
        base.campaign_status,
        base.campaign_start_date,
        base.campaign_end_date,
        base.campaign_budget,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "apple_search_ads"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
