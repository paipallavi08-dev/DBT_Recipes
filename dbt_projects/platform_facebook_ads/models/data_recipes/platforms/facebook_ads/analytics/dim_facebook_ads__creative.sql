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
        creative_id,
        creative_name,
        creative_asset_id,
        creative_status,
        creative_type,
        creative_image_url,
        creative_click_url,
        creative_url_tags,
        creative_title_name,
        creative_library_name,
        insertion_timestamp
    FROM {{ ref('dwh_facebook_ads__ad_dim') }}
),

transformations AS (
    SELECT
        base.creative_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "creative_name",
            lookup_source_column = "creative_name",
            table_alias = "friendly_names_lookup",
            target_column = "creative_name"
        ) }}
        base.creative_asset_id,
        base.creative_status,
        base.creative_type,
        base.creative_image_url,
        base.creative_click_url,
        base.creative_url_tags,
        base.creative_title_name,
        base.creative_library_name,
        base.insertion_timestamp
    FROM dwh_facebook_ads__ad_dim AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "facebook_ads"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY creative_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
