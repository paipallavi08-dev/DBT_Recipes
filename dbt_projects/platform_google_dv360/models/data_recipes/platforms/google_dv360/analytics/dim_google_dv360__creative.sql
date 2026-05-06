{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_dv360"],
        enabled = var('include_google_dv360', false)
    )
}}

WITH stg_google_dv360__ad_conversion AS (
    SELECT
        creative_id,
        creative_name,
        creative_height,
        creative_width,
        creative_size,
        creative_type,
        creative_max_video_duration_seconds,
        insertion_timestamp
    FROM {{ ref('stg_google_dv360__ad_conversion') }}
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
        base.creative_height,
        base.creative_width,
        base.creative_size,
        base.creative_type,
        base.creative_max_video_duration_seconds,
        base.insertion_timestamp
    FROM stg_google_dv360__ad_conversion AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "google_dv360"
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
