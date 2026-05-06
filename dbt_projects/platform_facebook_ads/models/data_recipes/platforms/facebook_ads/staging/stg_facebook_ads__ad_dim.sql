{{ dbt_measure_utils.standardised_materialisation_config('incremental', 'merge', 'unique_identifier_key') }}

{{
    config(
        schema = "staging",
        tags = ["staging", "facebook_ads"],
        enabled = var('include_facebook_ads', false),
        full_refresh = var('allow_full_refresh', false)
    )
}}

WITH source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_facebook_ads', 'raw_facebook-ads_dimensional_*') }}
),

transformations AS (
    SELECT

        -- Advertiser
        CAST(account_id AS STRING) AS advertiser_id,
        CAST(account_name AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaign_id AS STRING) AS campaign_id,
        CAST(campaign_name AS STRING) AS campaign_name,
        CAST(campaign_effective_status AS STRING) AS campaign_status,
        CAST(objective AS STRING) AS campaign_category,
        CAST(DATETIME(campaign_start_time) AS DATE) AS campaign_start_date,
        CAST(DATETIME(campaign_stop_time) AS DATE) AS campaign_end_date,
        CAST(buying_type AS STRING) AS campaign_buying_type,
        CAST(campaign_adlabels AS STRING) AS campaign_label,
        CAST(campaign_lifetime_budget AS NUMERIC) AS campaign_budget,

        -- Media Buy
        CAST(adset_id AS STRING) AS media_buy_id,
        CAST(adset_name AS STRING) AS media_buy_name,
        CAST(adset_effective_status AS STRING) AS media_buy_status,
        CAST(DATETIME(adset_start_time) AS DATE) AS media_buy_start_date,
        CAST(DATETIME(adset_end_time) AS DATE) AS media_buy_end_date,
        CAST(adset_targeting AS STRING) AS media_buy_targeting,
        CAST(adset_optimization_goal AS STRING) AS media_buy_cost_model,
        CAST(adset_billing_event AS STRING) AS media_buy_billing_event,
        CAST(adset_adlabels AS STRING) AS media_buy_label,
        CAST(adset_lifetime_budget AS NUMERIC) AS media_buy_budget,

        -- Creative
        CAST(ad_id AS STRING) AS creative_id,
        CAST(ad_name AS STRING) AS creative_name,
        CAST(ad_creative_id AS STRING) AS creative_asset_id,
        CAST(ad_creative_link_url AS STRING) AS creative_click_url,
        CAST(ad_creative_image_url AS STRING) AS creative_image_url,
        CAST(ad_creative_url_tags AS STRING) AS creative_url_tags,
        CAST(ad_creative_title AS STRING) AS creative_title_name,
        CAST(ad_creative_name AS STRING) AS creative_library_name,
        CAST(ad_creative_object_type AS STRING) AS creative_type,
        CAST(ad_status AS STRING) AS creative_status,
        CAST(account_currency AS STRING) AS currency,
        table_suffix AS table_suffix

    FROM source
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key([
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'creative_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM transformations
