{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "facebook_ads"],
        enabled = var('include_facebook_ads', false)
    )
}}

WITH dwh_facebook_ads__ad_dim AS (
    SELECT
        campaign_id,
        campaign_name,
        campaign_status,
        campaign_start_date,
        campaign_end_date,
        campaign_category,
        campaign_buying_type,
        campaign_label,
        campaign_budget,
        insertion_timestamp
    FROM {{ ref('dwh_facebook_ads__ad_dim') }}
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
        base.campaign_status,
        base.campaign_start_date,
        base.campaign_end_date,
        base.campaign_category,
        base.campaign_buying_type,
        base.campaign_label,
        base.campaign_budget,
        base.insertion_timestamp
    FROM dwh_facebook_ads__ad_dim AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "facebook_ads"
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
