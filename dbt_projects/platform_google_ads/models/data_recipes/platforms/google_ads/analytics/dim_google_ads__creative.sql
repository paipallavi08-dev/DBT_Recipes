{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads"],
        enabled = var('include_google_ads', false)
    )
}}

WITH stg_google_ads__ad_dim AS (
    SELECT
        creative_id,
        creative_name,
        creative_status,
        creative_type,
        creative_display_url,
        creative_final_url,
        creative_title_name,
        creative_headline,
        creative_height,
        creative_width,
        CONCAT(creative_width, 'x', creative_height) AS creative_size,
        creative_label,
        creative_tracking_url_template,
        insertion_timestamp
    FROM {{ ref('stg_google_ads__ad_dim') }}
),

pmax_default_creative AS (
    SELECT
        'PMAX Campaign-Google Cross-network-Default Ad' AS creative_id,
        'Default Ad' AS creative_name,
        'NA' AS creative_status,
        'NA' AS creative_type,
        'NA' AS creative_display_url,
        'NA' AS creative_final_url,
        'NA' AS creative_title_name,
        'NA' AS creative_headline,
        'NA' AS creative_height,
        'NA' AS creative_width,
        'NA' AS creative_size,
        'NA' AS creative_label,
        'NA' AS creative_tracking_url_template,
        CURRENT_TIMESTAMP AS insertion_timestamp
),

union_ctes AS (

    SELECT * FROM stg_google_ads__ad_dim
    UNION ALL
    SELECT * FROM pmax_default_creative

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
        base.creative_status,
        base.creative_type,
        base.creative_display_url,
        base.creative_final_url,
        base.creative_title_name,
        base.creative_headline,
        base.creative_height,
        base.creative_width,
        base.creative_size,
        base.creative_label,
        base.creative_tracking_url_template,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "google_ads"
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
