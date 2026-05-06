{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "twitter_ads"],
        schema = 'analytics',
        enabled = var('include_twitter_ads', false)
    )
}}

WITH

stg_twitter_ads__ad AS (
    SELECT
        '1_Ad' AS granularity,
        advertiser_id,
        advertiser_name,
        advertiser_id_ui,
        advertiser_timezone,
        insertion_timestamp
    FROM {{ ref('stg_twitter_ads__ad') }}
),

stg_twitter_ads__ad__age AS (
    SELECT
        '2_Age Demographics' AS granularity,
        advertiser_id,
        advertiser_name,
        CAST(NULL AS STRING) AS advertiser_id_ui,
        CAST(NULL AS STRING) AS advertiser_timezone,
        insertion_timestamp
    FROM {{ ref('stg_twitter_ads__ad__age') }}
),

stg_twitter_ads__ad__gender AS (
    SELECT
        '3_Gender Demographics' AS granularity,
        advertiser_id,
        advertiser_name,
        CAST(NULL AS STRING) AS advertiser_id_ui,
        CAST(NULL AS STRING) AS advertiser_timezone,
        insertion_timestamp
    FROM {{ ref('stg_twitter_ads__ad__gender') }}
),

union_ctes AS (

    SELECT * FROM stg_twitter_ads__ad
    UNION ALL
    SELECT * FROM stg_twitter_ads__ad__age
    UNION ALL
    SELECT * FROM stg_twitter_ads__ad__gender

),

transformations AS (
    SELECT
        base.granularity,
        base.advertiser_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "advertiser_name",
            lookup_source_column = "advertiser_name",
            table_alias = "friendly_names_lookup",
            target_column = "advertiser_name"
        ) }}
        base.advertiser_id_ui,
        base.advertiser_timezone,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "advertiser_name",
        lookup_source_column = "advertiser_name",
        table_alias = "friendly_names_lookup",
        platform = "twitter_ads"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY advertiser_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
