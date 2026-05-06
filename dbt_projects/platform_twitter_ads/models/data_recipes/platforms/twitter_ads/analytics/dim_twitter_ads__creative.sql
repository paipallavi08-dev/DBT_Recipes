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
        creative_id,
        creative_name,
        creative_tweet,
        creative_type,
        creative_created_at,
        creative_category,
        insertion_timestamp
    FROM {{ ref('stg_twitter_ads__ad') }}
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
        base.creative_tweet,
        base.creative_type,
        base.creative_created_at,
        base.creative_category,
        base.insertion_timestamp
    FROM stg_twitter_ads__ad AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "creative_name",
        lookup_source_column = "creative_name",
        table_alias = "friendly_names_lookup",
        platform = "twitter_ads"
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
