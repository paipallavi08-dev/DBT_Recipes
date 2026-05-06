{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "gemius"],
        enabled = var('include_gemius', false)
    )
}}

WITH stg_gemius__ad AS (
    SELECT
        campaign_id,
        campaign_name,
        insertion_timestamp
    FROM {{ ref('stg_gemius__ad') }}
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
        base.insertion_timestamp
    FROM stg_gemius__ad AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "gemius"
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
