{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "pinterest"],
        schema = 'analytics',
        enabled = var('include_pinterest', false)
    )
}}

WITH dwh_pinterest__ad AS (
    SELECT
        campaign_id,
        campaign_name,
        campaign_category,
        campaign_status,
        campaign_budget,
        campaign_end_date,
        campaign_created_date,
        campaign_start_date,
        campaign_type,
        insertion_timestamp
    FROM {{ ref('dwh_pinterest__ad') }}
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
        base.campaign_end_date,
        base.campaign_created_date,
        base.campaign_start_date,
        base.campaign_type,
        base.insertion_timestamp
    FROM dwh_pinterest__ad AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "pinterest"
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
