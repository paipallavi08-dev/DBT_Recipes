{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "snapchat"],
        enabled = var('include_snapchat', false)
    )
}}

WITH

stg_snapchat__adgroup_dim AS (
    SELECT
        media_buy_id,
        media_buy_name,
        media_buy_type,
        media_buy_status,
        media_buy_cost_model,
        media_buy_start_date,
        media_buy_end_date,
        media_buy_targeting_demographics_min_age,
        media_buy_targeting_demographics_max_age,
        media_buy_targeting_interests,
        media_buy_targeting_gender,
        media_buy_targeting_location,
        media_buy_targeting_device,
        {{ dbt_measure_utils.convert_micros('media_buy_budget') }} AS media_buy_budget,
        insertion_timestamp
    FROM {{ ref('stg_snapchat__adgroup_dim') }}
),

transformations AS (
    SELECT
        base.media_buy_id,
        {{ platform_data_mapping.apply_friendly_names_fields(
            lookup_dimension = "media_buy_name",
            lookup_source_column = "media_buy_name",
            table_alias = "friendly_names_lookup",
            target_column = "media_buy_name"
        ) }}
        base.media_buy_type,
        base.media_buy_status,
        base.media_buy_cost_model,
        base.media_buy_start_date,
        base.media_buy_end_date,
        base.media_buy_targeting_demographics_min_age,
        base.media_buy_targeting_demographics_max_age,
        base.media_buy_targeting_interests,
        base.media_buy_targeting_gender,
        base.media_buy_targeting_location,
        base.media_buy_targeting_device,
        base.media_buy_budget,
        base.insertion_timestamp
    FROM stg_snapchat__adgroup_dim AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "snapchat"
    ) }}
),

dedup AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY insertion_timestamp DESC
        ) AS row_num
    FROM transformations
    QUALIFY row_num = 1
)

SELECT * EXCEPT (row_num) FROM dedup
