{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "microsoft_ads"],
        enabled = var('include_microsoft_ads', false)
    )
}}

WITH

stg_microsoft_ads__ad_conversion AS (
    SELECT
        device_id,
        device_category,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__ad_conversion') }}
),

stg_microsoft_ads__campaign_conversion AS (
    SELECT
        device_id,
        device_category,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__campaign_conversion') }}
),

stg_microsoft_ads__keyword_conversion AS (
    SELECT
        device_id,
        device_category,
        insertion_timestamp
    FROM {{ ref('stg_microsoft_ads__keyword_conversion') }}
),

union_ctes AS (

    SELECT * FROM stg_microsoft_ads__ad_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__campaign_conversion
    UNION ALL
    SELECT * FROM stg_microsoft_ads__keyword_conversion

),

transformations AS (
    SELECT
        base.device_id,
        {{ platform_data_mapping.apply_data_hygiene_fields(
            lookup_dimension = "device_category",
            lookup_source_column = "device_category",
            table_alias = "hygiene_lookup",
            target_column = "device_category"
        ) }}
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_data_hygiene_join(
        lookup_dimension = "device_category",
        lookup_source_column = "device_category",
        table_alias = "hygiene_lookup"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY device_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
