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
        '1_Ad_Video' AS granularity,
        media_buy_id,
        media_buy_name,
        media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__ad_video') }}
),

google_ads_youtube__adgroup__age AS (
    SELECT
        '2_Age Demographics' AS granularity,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_type,
        insertion_timestamp
    FROM {{ ref('stg_google_ads_youtube__adgroup__age') }}
),

google_ads_youtube__adgroup__gender AS (
    SELECT
        '3_Gender Demographics' AS granularity,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS STRING) AS media_buy_type,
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
        base.granularity,
        base.media_buy_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "media_buy_name",
            lookup_source_column = "media_buy_name",
            table_alias = "friendly_names_lookup",
            target_column = "media_buy_name"
        ) }}
        base.media_buy_type,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "google_ads_youtube"
    ) }}

),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY granularity ASC, insertion_timestamp DESC -- Prioritise Adgroup Age Gender over Adgroup Video.
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
