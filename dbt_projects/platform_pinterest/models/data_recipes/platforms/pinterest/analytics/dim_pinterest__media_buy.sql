{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        tags = ["analytics", "pinterest"],
        schema = 'analytics',
        enabled = var('include_pinterest', false)
    )
}}

WITH dwh_pinterest__ad AS (
    SELECT
        media_buy_id,
        media_buy_name,
        media_buy_status,
        media_buy_targeting_device,
        media_buy_targeting_gender,
        media_buy_targeting_location,
        media_buy_targeting_type,
        media_buy_budget_type,
        media_buy_type,
        media_buy_billing_event,
        media_buy_start_date,
        media_buy_end_date,
        insertion_timestamp
    FROM {{ ref('dwh_pinterest__ad') }}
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
        base.media_buy_status,
        base.media_buy_targeting_device,
        base.media_buy_targeting_gender,
        base.media_buy_targeting_location,
        base.media_buy_targeting_type,
        base.media_buy_budget_type,
        base.media_buy_type,
        base.media_buy_billing_event,
        base.media_buy_start_date,
        base.media_buy_end_date,
        base.insertion_timestamp
    FROM dwh_pinterest__ad AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "pinterest"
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
