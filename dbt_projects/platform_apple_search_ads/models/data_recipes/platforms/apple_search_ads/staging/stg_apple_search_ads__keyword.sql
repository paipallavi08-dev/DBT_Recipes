{{ dbt_measure_utils.standardised_materialisation_config(type = 'incremental', strategy = 'insert_overwrite') }}
{{ dbt_measure_utils.table_partition_field(field = "event_date", data_type = "date", granularity = "day") }}

{{
    config(
        schema = "staging",
        tags = ["staging", "apple_search_ads"],
        enabled = var('include_apple_search_ads', false)
    )
}}

WITH

source AS (
    SELECT
        *,
        _TABLE_SUFFIX AS table_suffix
    FROM {{ source('raw_apple_search_ads', 'raw_apple-search-ads_keyword-device-performance_*') }}
    WHERE 1 = 1
    {{ dbt_measure_utils.load_based_filter(src_date_column = 'date') }}
),

transformations AS (

    SELECT

        -- Date
        CAST(date AS DATE) AS event_date,

        -- Advertiser
        CAST(organizationid AS STRING) AS advertiser_id,
        CAST(organizationname AS STRING) AS advertiser_name,

        -- Campaign
        CAST(campaignid AS STRING) AS campaign_id,
        CAST(campaignname AS STRING) AS campaign_name,
        CAST(campaign_status AS STRING) AS campaign_status,
        CAST(campaign_adchanneltype AS STRING) AS campaign_type,
        CAST(TIMESTAMP(campaign_starttime) AS DATE) AS campaign_start_date,
        CAST(TIMESTAMP(campaign_endtime) AS DATE) AS campaign_end_date,
        CAST(campaign_budgetamount_amount AS NUMERIC) AS campaign_budget,
        CAST(campaign_budgetamount_currency AS STRING) AS campaign_budget_currency,

        -- Media Buy
        CAST(adgroupid AS STRING) AS media_buy_id,
        CAST(adgroupname AS STRING) AS media_buy_name,
        CAST(TIMESTAMP(adgroup_starttime) AS DATE) AS media_buy_start_date,
        CAST(TIMESTAMP(adgroup_endtime) AS DATE) AS media_buy_end_date,
        CAST(adgroup_status AS STRING) AS media_buy_status,
        CAST(adgroup_displaystatus AS STRING) AS media_buy_display_status,
        CAST(adgroup_servingstatus AS STRING) AS media_buy_serving_status,
        CAST(adgroup_targetingdimensions_age AS STRING) AS media_buy_targeting_age,
        CAST(adgroup_targetingdimensions_gender AS STRING) AS media_buy_targeting_gender,
        CAST(adgroup_targetingdimensions_deviceclass AS STRING) AS media_buy_targeting_device,
        CAST(adgroup_targetingdimensions_country AS STRING) AS media_buy_targeting_country,
        CAST(adgroup_targetingdimensions_locality AS STRING) AS media_buy_targeting_location,
        CAST(adgroup_automatedkeywordsoptin AS STRING) AS search_match_enabled,
        CAST(adgroupdeleted AS STRING) AS is_media_buy_deleted,

        -- Keyword
        CAST(keywordid AS STRING) AS keyword_id,
        CAST(keyword AS STRING) AS keyword_name,
        CAST(keywordstatus AS STRING) AS keyword_status,
        CAST(keyworddisplaystatus AS STRING) AS keyword_display_status,
        CAST(matchtype AS STRING) AS keyword_match_type,
        CAST(deleted AS STRING) AS is_keyword_deleted,
        CAST(TIMESTAMP(modificationtime) AS DATE) AS keyword_modification_date,

        -- Device
        {{ dbt_measure_utils.generate_surrogate_key(['deviceclass']) }} AS device_id,
        CAST(deviceclass AS STRING) AS device_category,

        -- Currency & Cost Metrics
        CAST(localspend_currency AS STRING) AS currency,
        COALESCE(CAST(localspend_amount AS NUMERIC), 0) AS costs,

        -- Delivery Metrics
        COALESCE(CAST(taps AS INTEGER), 0) AS clicks,
        COALESCE(CAST(impressions AS INTEGER), 0) AS impressions,
        COALESCE(CAST(tapinstalls AS INTEGER), 0) AS app_installs,
        COALESCE(CAST(tapnewdownloads AS INTEGER), 0) AS app_new_downloads,
        COALESCE(CAST(tapredownloads AS INTEGER), 0) AS app_re_downloads,

        -- Conversion Metrics
        COALESCE(CAST(tapinstallrate AS NUMERIC), 0) AS conversion_rate,
        COALESCE(CAST(viewinstalls AS NUMERIC), 0) AS post_impression_conversions,

        -- Metadata
        table_suffix AS table_suffix

    FROM source
)

SELECT

    {{ dbt_measure_utils.generate_surrogate_key([
        'event_date',
        'advertiser_id',
        'campaign_id',
        'media_buy_id',
        'keyword_id',
        'device_id',
        'table_suffix'
    ]) }} AS unique_identifier_key,
    *,
    CURRENT_TIMESTAMP() AS insertion_timestamp

FROM transformations
