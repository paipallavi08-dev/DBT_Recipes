{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "snapchat"],
        enabled = var('include_snapchat', false)
    )
}}

WITH

stg_snapchat__advertiser_dim AS (
    SELECT
        advertiser_id,
        advertiser_name,
        advertiser_type,
        advertiser_status,
        {{ dbt_measure_utils.convert_micros('advertiser_budget') }} AS advertiser_budget,
        advertiser_organization_id,
        insertion_timestamp
    FROM {{ ref('stg_snapchat__advertiser_dim') }}
),

transformations AS (
    SELECT
        base.advertiser_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "advertiser_name",
            lookup_source_column = "advertiser_name",
            table_alias = "friendly_names_lookup",
            target_column = "advertiser_name"
        ) }}
        base.advertiser_type,
        base.advertiser_status,
        base.advertiser_budget,
        base.advertiser_organization_id,
        base.insertion_timestamp
    FROM stg_snapchat__advertiser_dim AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "advertiser_name",
        lookup_source_column = "advertiser_name",
        table_alias = "friendly_names_lookup",
        platform = "snapchat"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
