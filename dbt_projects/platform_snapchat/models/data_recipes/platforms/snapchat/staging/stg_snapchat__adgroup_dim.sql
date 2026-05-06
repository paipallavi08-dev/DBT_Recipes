{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "snapchat"],
        enabled = var('include_snapchat', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_snapchat', 'raw_snapchat_metadata-ad-squad_*') }}
    WHERE 1 = 1
),

transformations AS (

    SELECT

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,

        --Media Buy
        CAST(id AS STRING) AS media_buy_id,
        CAST(name AS STRING) AS media_buy_name,
        CAST(type AS STRING) AS media_buy_type,
        CAST(status AS STRING) AS media_buy_status,
        CAST(optimization_goal AS STRING) AS media_buy_cost_model,
        CAST(CAST(start_time AS TIMESTAMP) AS DATE) AS media_buy_start_date,
        CAST(CAST(end_time AS TIMESTAMP) AS DATE) AS media_buy_end_date,
        CAST(JSON_VALUE(targeting_demographics, '$[0].min_age') AS STRING) AS media_buy_targeting_demographics_min_age,
        CAST(JSON_VALUE(targeting_demographics, '$[0].max_age') AS STRING) AS media_buy_targeting_demographics_max_age,
        CAST(JSON_VALUE(targeting_demographics, '$[0].gender') AS STRING) AS media_buy_targeting_gender,
        CAST(
            JSON_EXTRACT_SCALAR(
                JSON_EXTRACT_ARRAY(REGEXP_REPLACE(targeting_interests, r"'([^']+)'", r'"\1"'))[OFFSET(0)], '$.category_id[0]'
            ) AS STRING
        ) AS media_buy_targeting_interests,
        CAST(targeting_locations AS STRING) AS media_buy_targeting_location,
        CAST(targeting_devices AS STRING) AS media_buy_targeting_device,
        CAST(targeting_demographics AS STRING) AS targeting_demographics,

        CAST(targeting_reach_status AS STRING) AS targeting_reach_status,
        CAST(targeting_regulated_content AS STRING) AS targeting_regulated_content,
        CAST(placement AS STRING) AS placement,
        CAST(billing_event AS STRING) AS billing_event,
        CAST(auto_bid AS STRING) AS auto_bid,
        CAST(target_bid AS STRING) AS target_bid,
        CAST(bid_strategy AS STRING) AS bid_strategy,
        CAST(lifetime_budget_micro AS NUMERIC) AS media_buy_budget,
        CAST(delivery_constraint AS STRING) AS delivery_constraint,
        CAST(pacing_type AS STRING) AS pacing_type,
        CAST(child_ad_type AS STRING) AS child_ad_type,
        CAST(forced_view_setting AS STRING) AS forced_view_setting,
        CAST(creation_state AS STRING) AS creation_state,
        CAST(delivery_status AS STRING) AS delivery_status,
        CAST(skadnetwork_properties AS STRING) AS skadnetwork_properties,
        CAST(targeting_geos AS STRING) AS targeting_geos,
        CAST(targeting_enable_targeting_expansion AS STRING) AS targeting_enable_targeting_expansion,
        CAST(targeting_auto_expansion_options AS STRING) AS targeting_auto_expansion_options,
        CAST(cap_and_exclusion_config AS STRING) AS cap_and_exclusion_config,
        CAST(daily_budget_micro AS STRING) AS daily_budget_micro,
        CAST(delivery_properties_version AS STRING) AS delivery_properties_version,
        CAST(bid_micro AS STRING) AS bid_micro,
        CAST(price_micro AS STRING) AS price_micro,
        CAST(brand_safety_config AS STRING) AS brand_safety_config,
        CAST(targeting_segments AS STRING) AS targeting_segments,
        CAST(ad_scheduling_config AS STRING) AS ad_scheduling_config,
        CAST(targeting_maid_status_spec AS STRING) AS targeting_maid_status_spec,
        CAST(measurement_provider_names AS STRING) AS measurement_provider_names,

        SAFE_CAST(updated_at AS TIMESTAMP) AS updated_at,
        SAFE_CAST(created_at AS TIMESTAMP) AS created_at,


        table_suffix AS table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'campaign_id',
        'media_buy_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
