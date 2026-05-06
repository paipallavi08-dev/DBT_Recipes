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
        media_buy_id,
        media_buy_name,
        media_buy_start_date,
        media_buy_end_date,
        media_buy_bid_strategy,
        media_buy_product_type,
        media_buy_type,
        media_buy_section,
        media_buy_goal,
        {{ dbt_measure_utils.convert_micros('media_buy_budget') }} AS media_buy_budget,
        media_buy_bid_amount_local_micro,
        media_buy_tracking_tags,
        insertion_timestamp
    FROM {{ ref('stg_twitter_ads__ad') }}
),

stg_twitter_ads__ad__age AS (
    SELECT
        '2_Age Demographics' AS granularity,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS DATE) AS media_buy_start_date,
        CAST(NULL AS DATE) AS media_buy_end_date,
        CAST(NULL AS STRING) AS media_buy_bid_strategy,
        CAST(NULL AS STRING) AS media_buy_product_type,
        CAST(NULL AS STRING) AS media_buy_type,
        CAST(NULL AS STRING) AS media_buy_section,
        CAST(NULL AS STRING) AS media_buy_goal,
        CAST(NULL AS NUMERIC) AS media_buy_budget,
        CAST(NULL AS NUMERIC) AS media_buy_bid_amount_local_micro,
        CAST(NULL AS STRING) AS media_buy_tracking_tags,
        insertion_timestamp
    FROM {{ ref('stg_twitter_ads__ad__age') }}
),

stg_twitter_ads__ad__gender AS (
    SELECT
        '3_Gender Demographics' AS granularity,
        media_buy_id,
        media_buy_name,
        CAST(NULL AS DATE) AS media_buy_start_date,
        CAST(NULL AS DATE) AS media_buy_end_date,
        CAST(NULL AS STRING) AS media_buy_bid_strategy,
        CAST(NULL AS STRING) AS media_buy_product_type,
        CAST(NULL AS STRING) AS media_buy_type,
        CAST(NULL AS STRING) AS media_buy_section,
        CAST(NULL AS STRING) AS media_buy_goal,
        CAST(NULL AS NUMERIC) AS media_buy_budget,
        CAST(NULL AS NUMERIC) AS media_buy_bid_amount_local_micro,
        CAST(NULL AS STRING) AS media_buy_tracking_tags,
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
        base.media_buy_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "media_buy_name",
            lookup_source_column = "media_buy_name",
            table_alias = "friendly_names_lookup",
            target_column = "media_buy_name"
        ) }}
        base.media_buy_start_date,
        base.media_buy_end_date,
        base.media_buy_bid_strategy,
        base.media_buy_product_type,
        base.media_buy_type,
        base.media_buy_section,
        base.media_buy_goal,
        base.media_buy_budget,
        base.media_buy_bid_amount_local_micro,
        base.media_buy_tracking_tags,
        base.insertion_timestamp
    FROM union_ctes AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "twitter_ads"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY granularity ASC, insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num, granularity) FROM dedup
