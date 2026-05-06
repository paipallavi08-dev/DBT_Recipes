{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "teads"],
        enabled = var('include_teads', false)
    )
}}

WITH stg_teads__ad AS (
    SELECT
        campaign_id,
        campaign_name,
        campaign_currency,
        insertion_timestamp
    FROM {{ ref('stg_teads__ad') }}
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
        base.campaign_currency,
        base.insertion_timestamp
    FROM stg_teads__ad AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "teads"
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
