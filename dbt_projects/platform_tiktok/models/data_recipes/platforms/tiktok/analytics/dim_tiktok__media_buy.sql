{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "tiktok"],
        schema = 'analytics',
        enabled = var('include_tiktok', false)
    )
}}

WITH stg_tiktok__adgroup_dim AS (
    SELECT
        media_buy_id,
        media_buy_name,
        media_buy_budget,
        media_buy_cost_model,
        media_buy_start_date,
        media_buy_end_date,
        media_buy_billing_event,
        insertion_timestamp
    FROM {{ ref('stg_tiktok__adgroup_dim') }}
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
        base.media_buy_budget,
        base.media_buy_cost_model,
        base.media_buy_start_date,
        base.media_buy_end_date,
        base.media_buy_billing_event,
        base.insertion_timestamp
    FROM stg_tiktok__adgroup_dim AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "tiktok"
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
