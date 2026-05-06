{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_cm360"],
        enabled = var('include_google_cm360', false)
    )
}}

WITH stg_google_cm360__ad AS (
    SELECT
        '1_Creative' AS granularity,
        campaign_id,
        campaign_name,
        campaign_start_date,
        campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_cm360__ad') }}
),

stg_google_cm360__ad_conversion AS (
    SELECT
        '2_Creative_Conversion' AS granularity,
        campaign_id,
        campaign_name,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_cm360__ad_conversion') }}
),

union_ctes AS (

    SELECT * FROM stg_google_cm360__ad
    UNION ALL
    SELECT * FROM stg_google_cm360__ad_conversion

),

transformations AS (
    SELECT
        base.granularity,
        base.campaign_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "campaign_name",
            lookup_source_column = "campaign_name",
            table_alias = "friendly_names_lookup",
            target_column = "campaign_name"
        ) }}
        base.campaign_start_date,
        base.campaign_end_date,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "google_cm360"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
