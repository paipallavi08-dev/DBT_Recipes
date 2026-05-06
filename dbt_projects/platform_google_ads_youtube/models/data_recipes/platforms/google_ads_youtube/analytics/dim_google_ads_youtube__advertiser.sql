{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "google_ads_youtube"],
        enabled = var('include_google_ads_youtube', false)
    )
}}

WITH

google_ads_youtube__ad_video AS (
    SELECT
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__ad_video') }}
),

google_ads_youtube__adgroup__age AS (
    SELECT
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__adgroup__age') }}
),

google_ads_youtube__adgroup__gender AS (
    SELECT
        advertiser_id,
        advertiser_name,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__adgroup__gender') }}
),

union_ctes AS (

    SELECT * FROM google_ads_youtube__ad_video
    UNION ALL
    SELECT * FROM google_ads_youtube__adgroup__age
    UNION ALL
    SELECT * FROM google_ads_youtube__adgroup__gender
),

transformations AS (
    SELECT
        base.advertiser_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "advertiser_name",
            lookup_source_column = "advertiser_name",
            table_alias = "friendly_names_lookup",
            target_column = "advertiser_name"
        ) }}
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "advertiser_name",
        lookup_source_column = "advertiser_name",
        table_alias = "friendly_names_lookup",
        platform = "google_ads_youtube"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
