{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "snapchat"],
        enabled = var('include_snapchat', false)
    )
}}

WITH

stg_snapchat__campaign_dim AS (
    SELECT
        campaign_id,
        campaign_name,
        campaign_category,
        campaign_status,
        {{ dbt_measure_utils.convert_micros('campaign_budget') }} AS campaign_budget,
        campaign_start_date,
        campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_snapchat__campaign_dim') }}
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
        base.campaign_category,
        base.campaign_status,
        base.campaign_budget,
        base.campaign_start_date,
        base.campaign_end_date,
        base.insertion_timestamp
    FROM stg_snapchat__campaign_dim AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "snapchat"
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
