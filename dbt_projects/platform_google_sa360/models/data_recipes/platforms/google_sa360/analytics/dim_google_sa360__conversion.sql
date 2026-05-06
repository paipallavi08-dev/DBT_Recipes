{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH

google_sa360__ad_conversion AS (
    SELECT
        '3_Creative' AS granularity,
        site_id,
        conversion_id,
        conversion_name,
        CAST(NULL AS STRING) AS conversion_category,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__ad_conversion') }}
),

google_sa360__adgroup_conversion AS (
    SELECT
        '2_Media_Buy' AS granularity,
        site_id,
        conversion_id,
        conversion_name,
        CAST(NULL AS STRING) AS conversion_category,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__adgroup_conversion') }}
),

google_sa360__campaign_conversion AS (
    SELECT
        '1_Campaign' AS granularity,
        site_id,
        conversion_id,
        conversion_name,
        conversion_category,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__campaign_conversion') }}
),

union_ctes AS (

    SELECT * FROM google_sa360__ad_conversion
    UNION ALL
    SELECT * FROM google_sa360__adgroup_conversion
    UNION ALL
    SELECT * FROM google_sa360__campaign_conversion

),

transformations AS (
    SELECT
        base.granularity,
        base.site_id,
        base.conversion_id,
        {{ platform_data_mapping.apply_data_hygiene_fields(
            lookup_dimension = "conversion_name",
            lookup_source_column = "conversion_name",
            table_alias = "hygiene_lookup",
            target_column = "conversion_name"
        ) }}
        base.conversion_category,
        base.insertion_timestamp
    FROM union_ctes AS base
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
            PARTITION BY site_id, conversion_id
            ORDER BY insertion_timestamp DESC, granularity ASC  -- Prioritise Campaign over Media Buy and Creative.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
