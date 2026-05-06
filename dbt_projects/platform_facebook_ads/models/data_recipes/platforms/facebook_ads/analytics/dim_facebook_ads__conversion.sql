{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "facebook_ads"],
        enabled = var('include_facebook_ads', false)
    )
}}

WITH dwh_facebook_ads__ad_conversion__device AS (
    SELECT
        conversion_id,
        conversion_name,
        insertion_timestamp
    FROM {{ ref('dwh_facebook_ads__ad_conversion__device') }}
),

dwh_facebook_ads__ad_conversion__age_gender AS (
    SELECT
        conversion_id,
        conversion_name,
        insertion_timestamp
    FROM {{ ref('dwh_facebook_ads__ad_conversion__age_gender') }}
),

facebook_ads_unioned_conversions AS (
    SELECT
        conversion_id,
        conversion_name,
        insertion_timestamp
    FROM dwh_facebook_ads__ad_conversion__device
    UNION ALL
    SELECT
        conversion_id,
        conversion_name,
        insertion_timestamp
    FROM dwh_facebook_ads__ad_conversion__age_gender
),

transformations AS (
    SELECT
        base.conversion_id,
        {{ platform_data_mapping.apply_data_hygiene_fields(
            lookup_dimension = "conversion_name",
            lookup_source_column = "conversion_name",
            table_alias = "hygiene_lookup",
            target_column = "conversion_name"
        ) }}
        base.insertion_timestamp
    FROM facebook_ads_unioned_conversions AS base
    {{ platform_data_mapping.apply_data_hygiene_join(
        lookup_dimension = "conversion_name",
        lookup_source_column = "conversion_name",
        table_alias = "hygiene_lookup"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY conversion_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
