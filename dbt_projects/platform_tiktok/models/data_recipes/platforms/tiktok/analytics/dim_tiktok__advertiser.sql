{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "tiktok"],
        schema = 'analytics',
        enabled = var('include_tiktok', false)
    )
}}

WITH stg_tiktok__advertiser_dim AS (
    SELECT
        advertiser_id,
        advertiser_name,
        advertiser_status,
        advertiser_address,
        advertiser_country,
        advertiser_company,
        insertion_timestamp
    FROM {{ ref('stg_tiktok__advertiser_dim') }}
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
        base.advertiser_status,
        base.advertiser_address,
        base.advertiser_country,
        base.advertiser_company,
        base.insertion_timestamp
    FROM stg_tiktok__advertiser_dim AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "advertiser_name",
        lookup_source_column = "advertiser_name",
        table_alias = "friendly_names_lookup",
        platform = "tiktok"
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
