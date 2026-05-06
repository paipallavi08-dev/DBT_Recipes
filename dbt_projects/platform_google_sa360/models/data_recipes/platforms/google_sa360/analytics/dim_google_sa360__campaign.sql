{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = 'analytics',
        tags = ["analytics", "google_sa360"],
        enabled = var('include_google_sa360', false)
    )
}}

WITH

stg_google_sa360__keyword AS (
    SELECT
        '4_Keyword' AS granularity,
        site_id,
        campaign_id,
        campaign_name,
        campaign_status,
        CAST(NULL AS STRING) AS campaign_type,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__keyword') }}
),

stg_google_sa360__ad AS (
    SELECT
        '2_Creative' AS granularity,
        site_id,
        campaign_id,
        campaign_name,
        campaign_status,
        CAST(NULL AS STRING) AS campaign_type,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__ad') }}
),

stg_google_sa360__adgroup AS (
    SELECT
        '6_Media_Buy' AS granularity,
        site_id,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_status,
        CAST(NULL AS STRING) AS campaign_type,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__adgroup') }}
),

stg_google_sa360__campaign AS (
    SELECT
        '1_Campaign' AS granularity,
        site_id,
        campaign_id,
        campaign_name,
        campaign_status,
        campaign_type,
        {{ dbt_measure_utils.convert_micros('campaign_budget') }} AS campaign_budget,
        campaign_start_date,
        campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__campaign') }}
),

stg_google_sa360__ad_conversion AS (
    SELECT
        '3_Creative_Conversion' AS granularity,
        site_id,
        campaign_id,
        campaign_name,
        campaign_status,
        CAST(NULL AS STRING) AS campaign_type,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__ad_conversion') }}
),

stg_google_sa360__adgroup_conversion AS (
    SELECT
        '7_Media_Buy_Conversion' AS granularity,
        site_id,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_status,
        CAST(NULL AS STRING) AS campaign_type,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__adgroup_conversion') }}
),

stg_google_sa360__campaign_conversion AS (
    SELECT
        '5_Campaign_Conversion' AS granularity,
        site_id,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_status,
        campaign_type,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__campaign_conversion') }}
),

stg_google_sa360__adgroup__age AS (
    SELECT
        '8_Age Demographics' AS granularity,
        CAST(NULL AS STRING) AS site_id,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_status,
        CAST(NULL AS STRING) AS campaign_type,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__adgroup__age') }}
),

stg_google_sa360__adgroup__gender AS (
    SELECT
        '9_Gender Demographics' AS granularity,
        CAST(NULL AS STRING) AS site_id,
        campaign_id,
        campaign_name,
        CAST(NULL AS STRING) AS campaign_status,
        CAST(NULL AS STRING) AS campaign_type,
        CAST(NULL AS NUMERIC) AS campaign_budget,
        CAST(NULL AS DATE) AS campaign_start_date,
        CAST(NULL AS DATE) AS campaign_end_date,
        insertion_timestamp
    FROM {{ ref('stg_google_sa360__adgroup__gender') }}
),

union_ctes AS (

    SELECT * FROM stg_google_sa360__keyword
    UNION ALL
    SELECT * FROM stg_google_sa360__ad
    UNION ALL
    SELECT * FROM stg_google_sa360__adgroup
    UNION ALL
    SELECT * FROM stg_google_sa360__campaign
    UNION ALL
    SELECT * FROM stg_google_sa360__ad_conversion
    UNION ALL
    SELECT * FROM stg_google_sa360__adgroup_conversion
    UNION ALL
    SELECT * FROM stg_google_sa360__campaign_conversion
    UNION ALL
    SELECT * FROM stg_google_sa360__adgroup__age
    UNION ALL
    SELECT * FROM stg_google_sa360__adgroup__gender

),

transformations AS (
    SELECT
        base.granularity,
        base.site_id,
        base.campaign_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "campaign_name",
            lookup_source_column = "campaign_name",
            table_alias = "friendly_names_lookup",
            target_column = "campaign_name"
        ) }}
        base.campaign_status,
        base.campaign_type,
        base.campaign_budget,
        base.campaign_start_date,
        base.campaign_end_date,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "campaign_name",
        lookup_source_column = "campaign_name",
        table_alias = "friendly_names_lookup",
        platform = "google_sa360"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY site_id, campaign_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
