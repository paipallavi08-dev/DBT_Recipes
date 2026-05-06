{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "ias"],
        enabled = var('include_ias', false)
    )
}}

WITH

stg_ias__adgroup__verification AS (
    SELECT
        'Ad Performance' AS source,
        campaign_id,
        campaign_name,
        campaign_start_date,
        campaign_end_date,
        CAST(NULL AS STRING) AS campaign_status,
        insertion_timestamp
    FROM {{ ref('stg_ias__adgroup__verification') }}
),

stg_ias__ad__fb_viewability AS (
    SELECT
        'FB Viewability' AS source,
        campaign_id,
        campaign_name,
        campaign_start_date,
        campaign_end_date,
        campaign_status,
        insertion_timestamp
    FROM {{ ref('stg_ias__ad__fb_viewability') }}
),

union_ctes AS (

    SELECT * FROM stg_ias__adgroup__verification
    UNION ALL
    SELECT * FROM stg_ias__ad__fb_viewability

),

transformations AS (
    SELECT
        base.source,
        base.campaign_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "campaign_name",
            lookup_source_column = "campaign_name",
            table_alias = "friendly_names_lookup",
            target_column = "campaign_name"
        ) }}
        base.campaign_start_date,
        base.campaign_end_date,
        base.campaign_status,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "ias"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY insertion_timestamp DESC, source DESC --prioritise FB viewability source over Ad performance
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, source) FROM dedup
