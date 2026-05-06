{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "facebook_ads"],
        enabled = var('include_facebook_ads', false)
    )
}}

WITH dwh_facebook_ads__ad_dim AS (
    SELECT
        media_buy_id,
        media_buy_name,
        media_buy_status,
        media_buy_start_date,
        media_buy_end_date,
        media_buy_type,
        media_buy_targeting_type,
        media_buy_targeting_age,
        media_buy_targeting_gender,
        media_buy_targeting_location,
        media_buy_targeting_device,
        media_buy_targeting_language,
        media_buy_targeting_audience,
        media_buy_cost_model,
        media_buy_billing_event,
        media_buy_label,
        media_buy_budget,
        insertion_timestamp
    FROM {{ ref('dwh_facebook_ads__ad_dim') }}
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
        base.media_buy_start_date,
        base.media_buy_end_date,
        base.media_buy_type,
        base.media_buy_targeting_type,
        base.media_buy_targeting_age,
        base.media_buy_targeting_gender,
        base.media_buy_targeting_location,
        base.media_buy_targeting_device,
        base.media_buy_targeting_language,
        base.media_buy_targeting_audience,
        base.media_buy_cost_model,
        base.media_buy_billing_event,
        base.media_buy_label,
        base.media_buy_budget,
        base.insertion_timestamp
    FROM dwh_facebook_ads__ad_dim AS base
    {{ platform_data_mapping.apply_friendly_names_join(
        lookup_dimension = "media_buy_name",
        lookup_source_column = "media_buy_name",
        table_alias = "friendly_names_lookup",
        platform = "facebook_ads"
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
