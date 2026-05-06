{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads_youtube"],
        enabled = var('include_google_ads_youtube', false)
    )
}}

WITH google_ads_youtube__ad_video AS (
    SELECT
        creative_id,
        creative_name,
        creative_type,
        creative_headline,
        creative_height,
        creative_width,
        CONCAT(creative_width, 'x', creative_height) AS creative_size,
        creative_label,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__ad_video') }}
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
        base.creative_type,
        base.creative_headline,
        base.creative_height,
        base.creative_width,
        base.creative_size,
        base.creative_label,
        base.insertion_timestamp
    FROM google_ads_youtube__ad_video AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "google_ads_youtube"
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
