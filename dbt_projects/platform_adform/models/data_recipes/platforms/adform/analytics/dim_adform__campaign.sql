{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "adform"],
        enabled = var('include_adform', false)
    )
}}

WITH dwh_adform__campaign_client_dim AS (
    SELECT

        campaign_id,
        campaign_name,
        campaign_type,
        campaign_start_date,
        campaign_end_date,
        campaign_currency,
        campaign_budget,

        insertion_timestamp

    FROM {{ ref('dwh_adform__campaign_client_dim') }}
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
        base.campaign_start_date,
        base.campaign_end_date,
        base.campaign_currency,
        base.campaign_budget,
        base.insertion_timestamp
    FROM dwh_adform__campaign_client_dim AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "adform"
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
