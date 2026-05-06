{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH

stg_google_sa360__ad AS (
    SELECT
        '1_Creative' AS granularity,
        site_id,
        creative_id,
        creative_name,
        creative_type,
        creative_status,
        creative_label,
        creative_headline,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__ad') }}
),

stg_google_sa360__ad_conversion AS (
    SELECT
        '2_Creative_Conversion' AS granularity,
        site_id,
        creative_id,
        creative_name,
        creative_type,
        CAST(NULL AS STRING) AS creative_status,
        creative_label,
        creative_headline,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__ad_conversion') }}
),

union_ctes AS (

    SELECT * FROM stg_google_sa360__ad
    UNION ALL
    SELECT * FROM stg_google_sa360__ad_conversion

),

transformations AS (
    SELECT
        base.granularity,
        base.site_id,
        base.creative_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "creative_name",
            lookup_source_column = "creative_name",
            table_alias = "friendly_names_lookup",
            target_column = "creative_name"
        ) }}
        base.creative_type,
        base.creative_status,
        base.creative_label,
        base.creative_headline,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "google_sa360"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY site_id, creative_id
            ORDER BY insertion_timestamp DESC, granularity ASC  -- Prioritise Creative over Creative Conversion.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
